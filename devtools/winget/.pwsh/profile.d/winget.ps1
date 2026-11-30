function wingot {
    param (
        [Parameter(ValueFromRemainingArguments = $true)]
        $options
    )

    winget @options --proxy http://127.0.0.1:7890
}
