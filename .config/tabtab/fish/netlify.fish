###-begin-netlify-completion-###
function _netlify_completion
  set cmd (commandline -o)
  set cursor (commandline -C)
  set words (count $cmd)

  set completions (eval env DEBUG=\"" \"" COMP_CWORD=\""$words\"" COMP_LINE=\""$cmd \"" COMP_POINT=\""$cursor\"" SHELL=fish /nix/store/cfm2bvjwl7f6ygwv1jyv0j8iv3fmrw41-netlify-cli-23.15.0/lib/node_modules/netlify-cli/dist/lib/completion/script.js completion-server -- $cmd)

  if [ "$completions" = "__tabtab_complete_files__" ]
    set -l matches (commandline -ct)*
    if [ -n "$matches" ]
      __fish_complete_path (commandline -ct)
    end
  else
    for completion in $completions
      echo -e $completion
    end
  end
end

complete -f -d 'netlify' -c netlify -a "(_netlify_completion)"
###-end-netlify-completion-###
