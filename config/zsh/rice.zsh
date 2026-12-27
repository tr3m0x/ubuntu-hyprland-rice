# Loaded at the end of ~/.zshrc. Only the prompt: no aliases, no options.
if [[ -o interactive && $TERM != (dumb|linux) ]] && (( $+commands[starship] )); then
    eval "$(starship init zsh)"
fi
