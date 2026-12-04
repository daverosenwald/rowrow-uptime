#!/usr/bin/env bash
# Uptime check: alerts on Telegram after 2 failed checks in a row, and once on recovery.
set -u
send() { curl -s -m 20 -o /dev/null "https://api.telegram.org/bot$TG_TOKEN/sendMessage" --data-urlencode "chat_id=$TG_CHAT" --data-urlencode "text=$1"; }
if [ "${TEST_ALERT:-false}" = "true" ]; then send "TEST: Row Row KDS uptime monitor is connected. It checks https://kds.rowrow.co every 5 minutes and alerts after 2 failures in a row."; exit 0; fi
fails=0; alerted=0; keepalive=0
[ -f state.txt ] && . ./state.txt
code=$(curl -s -m 25 -o body.html -w '%{http_code}' -A 'rowrow-uptime/1.0' "$CHECK_URL" || echo 000)
if [ "$code" = 200 ] && grep -q 'Row Row KDS' body.html; then ok=1; else ok=0; fi
rm -f body.html
nf=$fails; na=$alerted
if [ $ok = 1 ]; then
  if [ "$alerted" = 1 ]; then send "✅ The KDS is back up (kds.rowrow.co answers normally)."; fi
  nf=0; na=0
else
  nf=$((fails+1))
  if [ $nf -ge 2 ] && [ "$alerted" = 0 ]; then
    send "⚠️ The KDS is down: kds.rowrow.co failed 2 checks in a row (last answer: HTTP $code). If the Mac Mini restarted or lost power, someone needs to type its password at the Mac so it can finish starting up."
    na=1
  fi
fi
now=$(date +%s); nk=$keepalive
[ $((now-keepalive)) -gt 2592000 ] && nk=$now
echo "check: http=$code ok=$ok fails=$nf alerted=$na"
if [ "$nf" != "$fails" ] || [ "$na" != "$alerted" ] || [ "$nk" != "$keepalive" ]; then
  printf 'fails=%s\nalerted=%s\nkeepalive=%s\n' "$nf" "$na" "$nk" > state.txt
  git config user.name uptime-bot; git config user.email uptime-bot@users.noreply.github.com
  git add state.txt && git commit -qm "state: fails=$nf alerted=$na" && git push -q || echo "state push failed"
fi
