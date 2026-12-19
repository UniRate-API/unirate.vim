set nocompatible
source plugin/unirate.vim
let s:r = unirate#Rate('usd', 'eur')
call writefile(['rate ' . string(s:r)], '/dev/stdout', 'a')
let s:c = unirate#Convert('1,000', 'USD', 'JPY')
call writefile(['convert ' . string(s:c)], '/dev/stdout', 'a')
call setline(1, 'Price: 100 dollars')
call cursor(1, 9)
UniRateReplace EUR
call writefile(['replaced: ' . getline(1)], '/dev/stdout', 'a')
try
  call unirate#Rate('U SD', 'EUR')
catch /^UniRate:/
  call writefile(['bad code -> ' . v:exception], '/dev/stdout', 'a')
endtry
let g:unirate_api_key = 'invalid'
try
  call unirate#Rate('USD', 'EUR')
catch /^UniRate:/
  call writefile(['bad key -> ' . v:exception], '/dev/stdout', 'a')
endtry
qa!
