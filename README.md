# rowrow-uptime

Checks the Row Row KDS every 5 minutes from GitHub Actions (off the Mac Mini). Sends a Telegram alert after 2 failed checks in a row and one message when it recovers. Secrets: CHECK_URL, TG_TOKEN, TG_CHAT. `state.txt` holds the failure counter; a monthly keepalive commit stops GitHub from disabling the schedule.
