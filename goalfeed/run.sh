#!/command/with-contenv bashio
# shellcheck shell=bash

# Initialize command variable
CMD="./goalfeed --web --web-port 8080"


sanitize_input() {
    echo "$1" | grep -oE '\b[a-zA-Z0-9]{2,3}\b' | paste -sd, -
}

# Add "--<flag> <codes>" for a teams option. Skip the flag when the option is
# unset or nothing valid is left after sanitizing: an empty value would make
# Goalfeed read the next argument as the team list.
add_teams() {
    local option="$1" flag="$2" teams
    if bashio::config.has_value "$option"; then
        teams=$(sanitize_input "$(bashio::config "$option")") || teams=""
        if [ -n "$teams" ]; then
            CMD+=" --$flag $teams"
        else
            bashio::log.warning "Ignoring $option: no valid team codes in it"
        fi
    fi
}

add_teams 'mlb_teams' 'mlb'
add_teams 'nhl_teams' 'nhl'
# IIHF tournaments such as the World Juniors (needs Goalfeed 1.0.54 or later)
add_teams 'iihf_teams' 'iihf'

if bashio::config.true 'test_goals'; then
    CMD+=" --test-goals"
fi

# Hold back everything sent to Home Assistant so it lines up with a TV or
# stream. Goalfeed has no flag for this; it reads the GOALFEED_* env var.
# Goalfeed releases before this setting existed ignore it.
if bashio::config.has_value 'broadcast_delay_seconds'; then
    GOALFEED_HOME_ASSISTANT_BROADCAST_DELAY_SECONDS="$(bashio::config 'broadcast_delay_seconds')"
    export GOALFEED_HOME_ASSISTANT_BROADCAST_DELAY_SECONDS
fi

export SUPERVISOR_API=http://supervisor

echo "$CMD"
# Execute the command
$CMD