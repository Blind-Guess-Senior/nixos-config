# Fish completion for vinputctl

set -l commands on start off stop toggle status st history hist last failed transcribe tr clean

complete -c vinputctl -f

# Global help
complete -c vinputctl -n "__fish_use_subcommand" -s h -l help -d "Show help message"

# Subcommands
complete -c vinputctl -n "__fish_use_subcommand" -a on -d "Start ASR server and vinput daemon"
complete -c vinputctl -n "__fish_use_subcommand" -a off -d "Stop services and release VRAM"
complete -c vinputctl -n "__fish_use_subcommand" -a toggle -d "Toggle voice input services on/off"
complete -c vinputctl -n "__fish_use_subcommand" -a status -d "Show service status"
complete -c vinputctl -n "__fish_use_subcommand" -a history -d "Show recent transcript history"
complete -c vinputctl -n "__fish_use_subcommand" -a last -d "Print latest transcript text only"
complete -c vinputctl -n "__fish_use_subcommand" -a failed -d "List saved failed recordings"
complete -c vinputctl -n "__fish_use_subcommand" -a transcribe -d "Transcribe an audio file (default: last-failed.wav)"
complete -c vinputctl -n "__fish_use_subcommand" -a clean -d "Clean saved failed recordings"

# Subcommand options
complete -c vinputctl -n "__fish_seen_subcommand_from history hist" -s a -l all -d "Show all entries"
complete -c vinputctl -n "__fish_seen_subcommand_from transcribe tr" -s c -l copy -d "Copy result to clipboard"
complete -c vinputctl -n "__fish_seen_subcommand_from transcribe tr" -F
complete -c vinputctl -n "__fish_seen_subcommand_from clean" -l history -d "Also remove transcript history"
complete -c vinputctl -n "__fish_seen_subcommand_from $commands" -s h -l help -d "Show subcommand help"
