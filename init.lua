vim.g.mapleader = ' '
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.undofile = true
vim.opt.termguicolors = true
vim.opt.completeopt = 'menu,menuone,noselect'
vim.opt.autocomplete = true
vim.cmd('filetype plugin indent on')

vim.keymap.set('n', '<leader>q', '<cmd>quit<cr>', { desc = 'Quit' })
vim.keymap.set('n', '<leader>w', '<cmd>write<cr>', { desc = 'Write' })
vim.keymap.set('n', '<leader>wq', '<cmd>wq<cr>', { desc = 'Write and quit' })

require('config.templates')
require('config.runner')
require('config.tags').setup()
require('config.completion')
