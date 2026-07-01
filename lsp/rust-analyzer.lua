return {
  filetypes = { 'rust' },
  cmd = { 'rust-analyzer' },
  root_dir = function(buf, cb)
    local root = vim.fs.root(buf, { 'Cargo.toml' })
    if root then
      vim.system({ 'cargo', 'metadata', '--no-deps', '--format-version', '1' }, { cwd = root }, function(out)
        if out.code ~= 0 then
          cb(root)
        else
          local status, decoded = pcall(vim.json.decode, out.stdout)
          if status and decoded and decoded.workspace_root then
            cb(decoded.workspace_root)
          else
            cb(root)
          end
        end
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
