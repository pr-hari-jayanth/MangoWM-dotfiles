# Shared by bash and zsh. Keep this free of external commands.
for dir in "$HOME/.local/bin" "$HOME/.npm-global/bin" "$HOME/.config/emacs/bin" "$HOME/.grok/bin"; do
    case ":$PATH:" in
        *":$dir:"*) ;;
        *) [ -d "$dir" ] && PATH="$dir:$PATH" ;;
    esac
done
export PATH
