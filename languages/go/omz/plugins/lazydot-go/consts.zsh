() {
    : "${GO111MODULE:=on}"
    : "${GOPROXY:=https://goproxy.cn,direct}"
    : "${GOPATH:=${HOME}/.go}"
    export GO111MODULE GOPROXY GOPATH
}
