" unirate.vim - currency conversion and exchange rates inside Vim
" Uses the UniRate API (https://unirateapi.com). Needs curl on $PATH.
" Maintainer: UniRate API <rob@unirateapi.com>
" License: MIT

if exists('g:loaded_unirate') || &compatible
  finish
endif
let g:loaded_unirate = 1

function! s:Key() abort
  let l:key = get(g:, 'unirate_api_key', $UNIRATE_API_KEY)
  if empty(l:key)
    throw 'UniRate: set g:unirate_api_key or $UNIRATE_API_KEY (free key at https://unirateapi.com)'
  endif
  return l:key
endfunction

function! s:Code(c) abort
  let l:c = toupper(a:c)
  if l:c !~# '^[A-Z0-9]\{2,10}$'
    throw 'UniRate: invalid currency code ' . a:c
  endif
  return l:c
endfunction

function! s:Get(path, field) abort
  let l:url = 'https://api.unirateapi.com/api/' . a:path . '&api_key=' . s:Key()
  let l:cmd = 'curl -sS --max-time 10 -H ' . shellescape('Accept: application/json')
        \ . ' -A unirate.vim/0.1.0 -w ' . shellescape('\n%{http_code}') . ' ' . shellescape(l:url)
  let l:out = split(system(l:cmd), "\n")
  if v:shell_error || empty(l:out)
    throw 'UniRate: request failed (is curl installed?)'
  endif
  let l:status = l:out[-1]
  let l:body = join(l:out[:-2], "\n")
  if l:status ==# '401' | throw 'UniRate: invalid API key' | endif
  if l:status ==# '403' | throw 'UniRate: this endpoint needs a paid plan' | endif
  if l:status ==# '429' | throw 'UniRate: rate limit reached' | endif
  if l:status !=# '200' | throw 'UniRate: HTTP ' . l:status | endif
  let l:m = matchlist(l:body, '"' . a:field . '"\s*:\s*"\?\(-\?[0-9.eE+-]\+\)')
  if empty(l:m)
    throw 'UniRate: unexpected response'
  endif
  return str2float(l:m[1])
endfunction

function! unirate#Rate(from, to) abort
  return s:Get('rates?from=' . s:Code(a:from) . '&to=' . s:Code(a:to), 'rate')
endfunction

function! unirate#Convert(amount, from, to) abort
  let l:amt = str2float(substitute(a:amount, ',', '', 'g'))
  return s:Get('convert?from=' . s:Code(a:from) . '&to=' . s:Code(a:to)
        \ . '&amount=' . printf('%.6f', l:amt), 'result')
endfunction

" :UniRate 100 USD EUR   -> echo the converted amount
" :UniRate USD EUR       -> echo the rate
function! s:Command(...) abort
  try
    if a:0 == 3
      echo printf('%s %s = %.2f %s', a:1, toupper(a:2), unirate#Convert(a:1, a:2, a:3), toupper(a:3))
    elseif a:0 == 2
      echo printf('1 %s = %.4f %s', toupper(a:1), unirate#Rate(a:1, a:2), toupper(a:2))
    else
      echoerr 'Usage: :UniRate [amount] FROM TO'
    endif
  catch /^UniRate:/
    echohl ErrorMsg | echomsg v:exception | echohl None
  endtry
endfunction

" :UniRateReplace EUR  -> replace the number under the cursor (in g:unirate_base, default USD) with EUR
function! s:Replace(to) abort
  try
    let l:word = expand('<cWORD>')
    let l:num = matchstr(l:word, '-\?[0-9][0-9,]*\(\.[0-9]\+\)\?')
    if empty(l:num) | throw 'UniRate: no number under cursor' | endif
    let l:val = printf('%.2f', unirate#Convert(l:num, get(g:, 'unirate_base', 'USD'), a:to))
    let l:line = getline('.')
    let l:col = col('.') - 1
    let l:start = match(l:line, '\V' . escape(l:num, '\'), max([0, l:col - len(l:num)]))
    if l:start < 0 | throw 'UniRate: could not locate number' | endif
    call setline('.', strpart(l:line, 0, l:start) . l:val . strpart(l:line, l:start + len(l:num)))
  catch /^UniRate:/
    echohl ErrorMsg | echomsg v:exception | echohl None
  endtry
endfunction

command! -nargs=+ UniRate call s:Command(<f-args>)
command! -nargs=1 UniRateReplace call s:Replace(<f-args>)
