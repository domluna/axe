return {
  filetypes = { 'rust' },
  cmd = { 'rust-analyzer' },
  root_dir = function(buf, cb)
    local root = vim.fs.root(buf, { 'Cargo.toml' })
    if root then
      vim.system({ 'cargo', 'metadata', '--no-deps', '--format-version', '1' }, { cwd = root }, function(out)
        local dir = root
        if out.code == 0 then
          local ok, decoded = pcall(vim.json.decode, out.stdout)
          if ok and decoded and decoded.workspace_root then
            dir = decoded.workspace_root
          end
        end
        vim.schedule(function()
          cb(dir)
        end)
      end)
    else
      cb(nil)
    end
  end,
  settings = {
    autoformat = true,
    ['rust-analyzer'] = {
      check = {
        command = 'clippy',
      },
    },
  },
}
