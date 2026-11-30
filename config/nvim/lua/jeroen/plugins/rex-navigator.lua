return {
  "baggiponte/rex-navigator.nvim",
  main = "rex-navigator",
  lazy = false,
  init = function()
    -- Newer Rex builds only export REX_BLOCK, but the plugin gates its
    -- mappings on REX_SESSION. A block ID is accepted wherever Rex wants a
    -- session, so fall back to it.
    if (vim.env.REX_SESSION == nil or vim.env.REX_SESSION == "") and vim.env.REX_BLOCK then
      vim.env.REX_SESSION = vim.env.REX_BLOCK
    end
  end,
  opts = {},
}
