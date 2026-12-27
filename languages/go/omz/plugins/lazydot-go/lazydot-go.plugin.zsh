if [[ -z "${GO111MODULE}" ]]; then
    export GO111MODULE=on
fi
if [[ -z "${GOPROXY}" ]]; then
    export GOPROXY=https://goproxy.cn,direct
fi
if [[ -z "${GOPATH}" ]]; then
    export GOPATH="${HOME}/.go"
fi

zsh_add_path -f "${GOPATH}/bin"
