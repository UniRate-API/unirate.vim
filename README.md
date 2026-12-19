# unirate.vim

Currency conversion and live exchange rates inside Vim, powered by the [UniRate exchange-rate API](https://unirateapi.com).

```vim
:UniRate USD EUR          " 1 USD = 0.9342 EUR
:UniRate 250 GBP JPY      " 250 GBP = 51631.59 JPY
:UniRateReplace EUR       " replace the number under the cursor (USD) with EUR
```

Plain Vimscript; the only requirement is `curl`. Works in Vim 8+ and Neovim.

## Install

With vim-plug: `Plug 'UniRate-API/unirate.vim'`. Or with Vim 8 packages:

```sh
git clone https://github.com/UniRate-API/unirate.vim ~/.vim/pack/plugins/start/unirate.vim
```

## API key

Get a free key at [unirateapi.com](https://unirateapi.com), then `export UNIRATE_API_KEY=...` or `let g:unirate_api_key = '...'` in your vimrc. See `:help unirate`.

Endpoint reference: [unirateapi.com/apidocs](https://unirateapi.com/apidocs/).

## License

MIT
