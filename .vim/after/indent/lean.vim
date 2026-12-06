" lean.vim ships an empty indent script (no indentexpr), so Enter went back to
" column 0. Minimal Lean 4 indenting: keep the previous indent, one level more
" after a line that opens a block, match arms aligned on their `match`.

setlocal autoindent
setlocal indentexpr=GetLeanIndent()
setlocal indentkeys=0{,0},0),0],!^F,o,O,0=else,0=\|,0=⟩

if exists('*GetLeanIndent')
  finish
endif

" Line ends with something that opens a block
let s:opens = '\%(:=\|=>\|\<by\|\<do\|\<then\|\<else\|\<where\|\<from\|(\|\[\|{\|⟨\)\s*$'

function! GetLeanIndent() abort
  let l:pnum = prevnonblank(v:lnum - 1)
  if l:pnum == 0
    return 0
  endif
  let l:cur = getline(v:lnum)

  " top-level declarations always start at column 0
  if l:cur =~# '^\s*\%(@\[\|#\|\<\%(def\|theorem\|lemma\|abbrev\|structure\|inductive\|class\|instance\|example\|namespace\|section\|end\|open\|import\|variable\|universe\|private\|protected\|noncomputable\|deriving\|termination_by\|decreasing_by\)\>\)'
    return 0
  endif

  let l:prev = substitute(getline(l:pnum), '\s*--.*$', '', '')
  let l:pind = indent(l:pnum)

  " closing bracket: back one level
  if l:cur =~# '^\s*[)\]}⟩]'
    return max([l:pind - shiftwidth(), 0])
  endif

  " else: align on the nearest `if`
  if l:cur =~# '^\s*else\>'
    let l:if = search('\<if\>', 'bnW')
    return l:if > 0 ? indent(l:if) : l:pind
  endif

  " match arm: align on the previous arm, or on the `match ... with` line
  if l:cur =~# '^\s*|'
    let l:n = l:pnum
    while l:n > 0
      let l:l = getline(l:n)
      if l:l =~# '^\s*|' || l:l =~# '\<with\s*$'
        return indent(l:n)
      endif
      let l:n = prevnonblank(l:n - 1)
    endwhile
    return l:pind
  endif

  " `match x with` keeps its indent, arms go at the same level
  if l:prev =~# '\<with\s*$'
    return l:pind
  endif

  if l:prev =~# s:opens
    return l:pind + shiftwidth()
  endif

  return l:pind
endfunction
