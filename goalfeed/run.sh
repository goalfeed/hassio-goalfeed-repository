#!/command/with-contenv bashio
# shellcheck shell=bash

# Initialize command variable
CMD="./goalfeed --web --web-port 8080"


sanitize_input() {
    echo "$1" | grep -oE '\b[a-zA-Z0-9]{2,3}\b' | paste -sd, -
}

# Check if mlb_teams has a value in the configuration
if bashio::config.has_value 'mlb_teams'; then
    MLB_TEAMS=$(bashio::config 'mlb_teams')
    # Sanitize the input
    MLB_TEAMS=$(sanitize_input "$MLB_TEAMS")
    CMD+=" --mlb $MLB_TEAMS"
fi

# Check if nhl_teams has a value in the configuration
if bashio::config.has_value 'nhl_teams'; then
    NHL_TEAMS=$(bashio::config 'nhl_teams')
    # Sanitize the input
    NHL_TEAMS=$(sanitize_input "$NHL_TEAMS")
    CMD+=" --nhl $NHL_TEAMS"
fi

# Check if iihf_teams has a value in the configuration (IIHF tournaments such
# as the World Juniors; needs Goalfeed 1.0.54 or later for --iihf)
if bashio::config.has_value 'iihf_teams'; then
    IIHF_TEAMS=$(bashio::config 'iihf_teams')
    # Sanitize the input
    IIHF_TEAMS=$(sanitize_input "$IIHF_TEAMS")
    CMD+=" --iihf $IIHF_TEAMS"
fi

if bashio::config.true 'test_goals'; then
    CMD+=" --test-goals"
fi

# Hold back everything sent to Home Assistant so it lines up with a TV or
# stream. Goalfeed has no flag for this; it reads the GOALFEED_* env var.
# Goalfeed releases before this setting existed ignore it.
if bashio::config.has_value 'broadcast_delay_seconds'; then
    export GOALFEED_HOME_ASSISTANT_BROADCAST_DELAY_SECONDS="$(bashio::config 'broadcast_delay_seconds')"
fi

export SUPERVISOR_API=http://supervisor

echo "$CMD"
# Execute the command
$CMD