() {
    local write_format="${HOME}/.config/curl/write-format.txt"
    local ua="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_11_6) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/63.0.3239.84 Safari/537.36"
    local mua="Mozilla/5.0 (iPhone; CPU iPhone OS 11_0_3 like Mac OS X) AppleWebKit/604.1.38 (KHTML, like Gecko) Mobile/15A432 NetType/WIFI"

    alias fcurl="curl -w \"@${write_format}\""
    alias fucurl="curl -A \"${ua}\" -w \"@${write_format}\""
    alias fmcurl="curl -A \"${mua}\" -w \"@${write_format}\""
}
