#!/usr/bin/env bash

soundux_cmd="soundux"
obs_cmd="obs"
bot_token="12345"

open_url() {
    local url="$1"
    if command -v xdg-open >/dev/null 2>&1; then
        nohup xdg-open "$url" >/dev/null 2>&1 &
    elif command -v open >/dev/null 2>&1; then
        nohup open "$url" >/dev/null 2>&1 &
    else
        echo "No browser opener found (xdg-open/open). URL: $url"
    fi
}

launch_app() {
    local cmd="$1"
    local name="$2"
    if command -v "$cmd" >/dev/null 2>&1; then
        nohup "$cmd" >/dev/null 2>&1 &
        echo "Launched $name."
    else
        echo "$name ('$cmd') was not found in PATH."
    fi
}

show_menu() {
    echo "1 - Webhook spammer"
    echo "2 - Webhook deleter"
    echo "3 - Webhook checker"
    echo "4 - Run Soundux"
    echo "5 - Run OBS"
    echo "6 - List of temp mail websites"
    echo "7 - Invite checker"
    echo "8 - User checker (must have bot token)"
    echo
    echo "111 - Clear console"
    echo "1111 - Exit"
    echo
}

spammer() {
    read -rp "Webhook: " webhook
    read -rp "Username: " username
    read -rp "Message: " message
    read -rp "Amount: " amount
    read -rp "Delay (seconds): " delay

    # Escape double quotes in username and message for valid JSON
    local esc_user="${username//\"/\\\"}"
    local esc_msg="${message//\"/\\\"}"
    local payload
    payload=$(printf '{"username":"%s","content":"%s"}' "$esc_user" "$esc_msg")

    for ((x = 1; x <= amount; x++)); do
        sleep "$delay"
        curl -s -H "Content-Type: application/json" -d "$payload" "$webhook"
        echo
    done
    echo
}

deleter() {
    read -rp "Webhook: " webhook
    echo
    curl -s -X DELETE "$webhook"
    echo
    echo
}

checker() {
    read -rp "Webhook: " webhook
    echo
    curl -s "$webhook"
    echo
    echo
}

temp_mail() {
    local ans

    echo "temp-mail.org"
    read -rp "Open in browser? (Y/n): " ans
    if [[ "$ans" == "Y" || "$ans" == "y" ]]; then
        open_url "https://www.temp-mail.org/"
    fi
    echo

    echo "eztempmail.com"
    read -rp "Open in browser? (Y/n): " ans
    if [[ "$ans" == "Y" || "$ans" == "y" ]]; then
        open_url "https://www.eztempmail.com/"
    fi
    echo
}

server_checker() {
    read -rp "Server invite code: " invite
    echo
    curl -s "https://discord.com/api/v10/invites/${invite}"
    echo
    echo
}

user_checker() {
    read -rp "User ID: " user_id
    echo
    curl -s -H "Authorization: Bot ${bot_token}" "https://discord.com/api/v9/users/${user_id}"
    echo
    echo
}

show_menu

while true; do
    read -rp "Enter an number: " choice
    echo

    case "$choice" in
        1) spammer ;;
        2) deleter ;;
        3) checker ;;
        4) launch_app "$soundux_cmd" "Soundux" ;;
        5) launch_app "$obs_cmd" "OBS" ;;
        6) temp_mail ;;
        7) server_checker ;;
        8) user_checker ;;
        111) clear ;;
        1111) exit 0 ;;
        *)
            echo "Error"
            echo
            ;;
    esac
done
