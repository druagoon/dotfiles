() {
    local write_format="${HOME}/.config/curl/write-format.txt"
    local ua="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/136.0.0.0 Safari/537.36"
    local mua="Mozilla/5.0 (iPhone; CPU iPhone OS 18_4 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.4 Mobile/15E148 Safari/604.1"

    alias fcurl="curl -w \"@${write_format}\""
    alias fucurl="curl -A \"${ua}\" -w \"@${write_format}\""
    alias fmcurl="curl -A \"${mua}\" -w \"@${write_format}\""
}
