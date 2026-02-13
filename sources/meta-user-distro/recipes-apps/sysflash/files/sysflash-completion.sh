#/usr/bin/env bash

_completion_sysflash() {
	local curr_arg cmd

	cmd="${COMP_WORDS[0]}"
	if [[ "$cmd" == "sudo" ]]; then
		cmd="${COMP_WORDS[1]}"
		COMP_WORDS=("${COMP_WORDS[@]:1}")
		((COMP_CWORD--))
	fi

	if [[ "$cmd" != "sysflash" ]]; then
		return 0
	fi

	curr_arg="${COMP_WORDS[COMP_CWORD]}"

	local file_list
	file_list=$(sysflash --list)

	COMPREPLY=($(compgen -W "$file_list" -- "$curr_arg"))
}

complete -F _completion_sysflash sysflash
complete -F _completion_sysflash sudo
