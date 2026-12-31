# The weather card comes back after a failed request. Run: tools/nested.sh tests/weather-session.sh OUTPUT_DIR
# A copy asks a small server here, which fails the first time, and waits one second instead of a minute.
out=$1; mkdir -p "$out"; copy=$MONOLIT_CONFIG_DIR/repo; mkdir -p "$copy"
cp -r bin components i18n logic services surfaces theme widgets assets shell.qml "$copy"
cat > "$MONOLIT_CONFIG_DIR/server.py" <<'P'
import http.server, json, sys
asked = 0
class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        global asked
        asked += 1
        print(self.path.split("?")[0], flush=True)
        days = ["2027-01-0%d" % d for d in range(1, 5)]
        body = {"results": [{"latitude": 1, "longitude": 1, "name": "Testville"}]} if "search" in self.path else {"current": {"temperature_2m": 21, "weather_code": 2}, "daily": {"time": days, "weather_code": [2] * 4, "temperature_2m_max": [25] * 4, "temperature_2m_min": [18] * 4}}
        self.send_response(503 if asked == 1 else 200); self.end_headers(); self.wfile.write(json.dumps(body).encode())
s = http.server.HTTPServer(("127.0.0.1", 0), H); open(sys.argv[1], "w").write(str(s.server_port)); s.serve_forever()
P
python3 "$MONOLIT_CONFIG_DIR/server.py" "$MONOLIT_CONFIG_DIR/port" > "$out/asked.log" & server=$!; trap 'kill $server' EXIT; sleep .6
sed -i -E "s#https://(geocoding-)?api.open-meteo.com#http://127.0.0.1:$(cat "$MONOLIT_CONFIG_DIR/port")#" "$copy/services/Weather.qml"
sed -i 's/? 60000 :/? 1000 :/' "$copy/widgets/WeatherWidget.qml"
echo "{\"wallpaper\": \"$WALL\", \"weather\": {\"place\": \"Testville\"}}" > "$MONOLIT_CONFIG_DIR/config.json"
qs -p "$copy" --no-color > "$out/shell.log" 2>&1 & sleep 5; grim -o "$SCREEN" "$out/weather.png"
got=$(tr '\n' ' ' < "$out/asked.log"); [ "$got" = "/v1/search /v1/search /v1/forecast " ] && echo "ok   a failed request is tried again, a good one is not" || echo "FAIL asked: $got"
w=$(grep -vE 'INFO|portal|qt.svg' "$out/shell.log"); [ -z "$w" ] && echo "ok   no QML warnings" || echo "FAIL warnings: $w"
