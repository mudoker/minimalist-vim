require "nvchad.autocmds"

-- Automatically show diagnostic floating window when cursor rests on an issue/line in Normal mode
local diag_float_win = nil
vim.api.nvim_create_autocmd({ "CursorHold" }, {
  desc = "Auto open diagnostic float on cursor hover in Normal mode",
  callback = function()
    -- Never show or interfere when typing commands, in insert mode, or during completion
    if vim.fn.getcmdtype() ~= "" then
      return
    end
    local mode = vim.api.nvim_get_mode().mode
    if mode ~= "n" then
      return
    end
    local cmp_ok, cmp = pcall(require, "cmp")
    if cmp_ok and cmp.visible() then
      return
    end

    -- If a diagnostic float is already active and valid, don't recreate to prevent screen redraw stutter
    if diag_float_win and vim.api.nvim_win_is_valid(diag_float_win) then
      return
    end

    local bufnr = vim.api.nvim_get_current_buf()
    local line = vim.api.nvim_win_get_cursor(0)[1] - 1
    local diags = vim.diagnostic.get(bufnr, { lnum = line })
    if #diags > 0 then
      local _, winid = vim.diagnostic.open_float({
        focusable = false,
        close_events = { "BufLeave", "CursorMoved", "InsertEnter", "FocusLost", "CmdlineEnter" },
        border = "rounded",
        source = "always",
        prefix = " ",
      })
      diag_float_win = winid
    end
  end,
})


vim.filetype.add({
  extension = {
    ino = "arduino",
  },
})

-- Helper to parse the simple sketch.yaml structure
local function parse_yaml(content)
  local data = { profiles = {} }
  local current_profile = nil
  local in_libraries = false

  for line in string.gmatch(content, "[^\r\n]+") do
    local def_prof = string.match(line, "^default_profile:%s*([%w_]+)")
    if def_prof then
      data.default_profile = def_prof
    else
      local prof_name = string.match(line, "^%s%s([%w_]+):%s*$")
      if prof_name then
        current_profile = prof_name
        data.profiles[current_profile] = { libraries = {}, custom_lines = {} }
        in_libraries = false
      elseif current_profile then
        local fqbn = string.match(line, "^%s%s%s%sfqbn:%s*(.*)$")
        local notes = string.match(line, "^%s%s%s%snotes:%s*(.*)$")
        local libs_header = string.match(line, "^%s%s%s%slibraries:%s*(.*)$")

        if fqbn then
          data.profiles[current_profile].fqbn = string.gsub(fqbn, '^%s*(.-)%s*$', '%1')
          in_libraries = false
        elseif notes then
          data.profiles[current_profile].notes = string.gsub(notes, '^%s*(.-)%s*$', '%1')
          in_libraries = false
        elseif libs_header then
          in_libraries = true
          data.profiles[current_profile].libraries = {}
        elseif in_libraries then
          local lib_item = string.match(line, "^%s%s%s%s%s%s%-%s*(.*)$")
          if lib_item then
            lib_item = string.gsub(lib_item, '^%s*(.-)%s*$', '%1')
            table.insert(data.profiles[current_profile].libraries, lib_item)
          else
            in_libraries = false
            -- Since it didn't match library item, treat it as custom line
            table.insert(data.profiles[current_profile].custom_lines, line)
          end
        else
          -- Any other line under the profile gets collected as custom config line
          table.insert(data.profiles[current_profile].custom_lines, line)
        end
      end
    end
  end
  return data
end

-- Helper to serialize the data table back to standard YAML format
local function serialize_yaml(data)
  local lines = {}
  table.insert(lines, "# Arduino CLI project configuration")
  table.insert(lines, "default_profile: " .. (data.default_profile or "lolin_s2_mini"))
  table.insert(lines, "profiles:")
  
  local sorted_profiles = {}
  for name, _ in pairs(data.profiles) do
    table.insert(sorted_profiles, name)
  end
  table.sort(sorted_profiles)

  for _, name in ipairs(sorted_profiles) do
    local prof = data.profiles[name]
    table.insert(lines, "  " .. name .. ":")
    if prof.fqbn then
      table.insert(lines, "    fqbn: " .. prof.fqbn)
    end
    if prof.notes then
      table.insert(lines, "    notes: " .. prof.notes)
    end
    
    -- Insert any other custom lines preserved from the parsing
    if prof.custom_lines then
      for _, cline in ipairs(prof.custom_lines) do
        table.insert(lines, cline)
      end
    end
    
    if prof.libraries and #prof.libraries > 0 then
      table.insert(lines, "    libraries:")
      for _, lib in ipairs(prof.libraries) do
        table.insert(lines, "      - " .. lib)
      end
    else
      table.insert(lines, "    libraries: []")
    end
  end
  return table.concat(lines, "\n") .. "\n"
end

-- Update sketch.yaml file dynamically (exact match sync via parser & serializer)
local function update_sketch_yaml(sketch_dir, libraries_to_write)
  local sketch_path = sketch_dir .. "/sketch.yaml"
  
  -- Safety: Do not write sketch.yaml at the workspace root
  if sketch_path == "/home/mudoker/mudoker/projects/kitto-bot-v2/sketch.yaml" then
    os.remove(sketch_path)
    return
  end

  local content = ""
  local f = io.open(sketch_path, "r")
  if f then
    content = f:read("*all")
    f:close()
  end

  -- If sketch.yaml doesn't exist, use default template
  if content == "" then
    content = [[# Arduino CLI project configuration
default_profile: lolin_s2_mini
profiles:
  lolin_s2_mini:
    fqbn: esp32:esp32:lolin_s2_mini
    notes: Lolin S2 Mini profile
    libraries: []
]]
  end

  local ok, data = pcall(parse_yaml, content)
  if not ok or not data or not data.profiles then
    data = {
      default_profile = "lolin_s2_mini",
      profiles = {
        lolin_s2_mini = {
          fqbn = "esp32:esp32:lolin_s2_mini",
          notes = "Lolin S2 Mini profile",
          libraries = {}
        }
      }
    }
  end

  local default_profile = data.default_profile or "lolin_s2_mini"
  
  -- Update libraries list for ALL profiles
  for name, profile in pairs(data.profiles) do
    profile.libraries = libraries_to_write
  end

  -- Serialize and write back
  local new_content = serialize_yaml(data)
  local wf = io.open(sketch_path, "w")
  if wf then
    wf:write(new_content)
    wf:close()
    vim.notify("sketch.yaml libraries successfully synchronized.", vim.log.levels.INFO)
    
    -- Regenerate compilation database for clangd intellisense in .h files
    vim.fn.jobstart({"arduino-cli", "compile", "--only-compilation-database", "--build-path", sketch_dir .. "/build", "--profile", default_profile}, {
      cwd = sketch_dir,
      on_exit = function(_, code)
        if code == 0 then
          vim.notify("Compilation database regenerated successfully for C++ intellisense.", vim.log.levels.INFO)
        else
          vim.notify("Failed to regenerate compilation database.", vim.log.levels.WARN)
        end
      end
    })
  end
end

-- Resolve installed library names and versions to update sketch.yaml
local function resolve_and_write_yaml(sketch_dir, headers)
  if #headers == 0 then
    update_sketch_yaml(sketch_dir, {})
    return
  end

  -- Normalise a library name for fuzzy fallback matching:
  -- lower-case and collapse underscores → spaces so that
  -- "Adafruit_SSD1306" == "Adafruit SSD1306".
  local function norm(s)
    return string.lower(string.gsub(s or "", "_", " "))
  end

  local stdout_chunks = {}
  vim.fn.jobstart({"arduino-cli", "lib", "list", "--json"}, {
    on_stdout = function(_, data)
      if data then
        for _, line in ipairs(data) do
          table.insert(stdout_chunks, line)
        end
      end
    end,
    on_exit = function()
      local raw = table.concat(stdout_chunks, "\n")
      if raw ~= "" then
        local ok, parsed = pcall(vim.json.decode, raw)
        if ok and parsed and parsed.installed_libraries then
          -- Step 1: Find direct libraries matching scanned headers.
          -- Primary:  match via provides_includes (exact header filename).
          -- Fallback: normalised name comparison (handles underscore/space variants).
          local direct_libs = {}
          local direct_seen = {}
          for _, header in ipairs(headers) do
            local lib_name = string.gsub(header, "%.h$", "")
            local found = false
            for _, entry in ipairs(parsed.installed_libraries) do
              local lib = entry.library or entry
              -- Primary: exact header filename match via provides_includes
              if lib and lib.provides_includes then
                for _, inc in ipairs(lib.provides_includes) do
                  if inc == header then
                    if not direct_seen[lib.name] then
                      direct_seen[lib.name] = true
                      table.insert(direct_libs, lib.name)
                    end
                    found = true
                    break
                  end
                end
              end
              -- Fallback: normalised name (e.g. Adafruit_SSD1306 == Adafruit SSD1306)
              if lib and not found and norm(lib.name) == norm(lib_name) then
                if not direct_seen[lib.name] then
                  direct_seen[lib.name] = true
                  table.insert(direct_libs, lib.name)
                end
                found = true
              end
              if found then break end
            end
          end

          -- Step 2: Query dependencies for each direct library recursively/sequentially
          local all_resolved_libs = {}
          local resolved_seen = {}
          
          local function get_deps(idx)
            if idx > #direct_libs then
              -- Sort libraries alphabetically
              table.sort(all_resolved_libs)
              -- We are done, write to sketch.yaml!
              update_sketch_yaml(sketch_dir, all_resolved_libs)
              return
            end
            
            local lib_to_query = direct_libs[idx]
            local dep_stdout = {}
            vim.fn.jobstart({"arduino-cli", "lib", "deps", lib_to_query, "--json"}, {
              on_stdout = function(_, data)
                if data then
                  for _, line in ipairs(data) do
                    table.insert(dep_stdout, line)
                  end
                end
              end,
              on_exit = function()
                local dep_raw = table.concat(dep_stdout, "\n")
                local has_deps = false
                if dep_raw ~= "" then
                  local dep_ok, dep_parsed = pcall(vim.json.decode, dep_raw)
                  if dep_ok and dep_parsed and dep_parsed.dependencies
                      and #dep_parsed.dependencies > 0 then
                    has_deps = true
                    for _, dep in ipairs(dep_parsed.dependencies) do
                      local dep_name = dep.name
                      local dep_ver = dep.version_installed or dep.version_required or "0.0.0"
                      local entry_str = dep_name .. " (" .. dep_ver .. ")"
                      if not resolved_seen[entry_str] then
                        resolved_seen[entry_str] = true
                        table.insert(all_resolved_libs, entry_str)
                      end
                    end
                  end
                end
                -- If deps query returned nothing (empty list or failed), has_deps=false;
                -- the direct library is still guaranteed to be added below.
                -- Fallback: if it failed to run or query, still ensure the direct library itself is added
                local direct_ver = "0.0.0"
                for _, entry in ipairs(parsed.installed_libraries) do
                  local lib = entry.library or entry
                  if lib and lib.name == lib_to_query then
                    direct_ver = lib.version or "0.0.0"
                    break
                  end
                end
                local direct_entry_str = lib_to_query .. " (" .. direct_ver .. ")"
                if not resolved_seen[direct_entry_str] then
                  resolved_seen[direct_entry_str] = true
                  table.insert(all_resolved_libs, direct_entry_str)
                end

                get_deps(idx + 1)
              end
            })
          end

          get_deps(1)
        end
      end
    end
  })
end

-- Scan imports, install missing packages and sync sketch.yaml.
-- Recursively reads all source files under sketch_dir so that
-- #include directives in src/ sub-modules are picked up even when
-- firmware.ino itself is a pure orchestrator with no library includes.
local function sync_ino_deps(bufnr, file_path)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  file_path = file_path or vim.api.nvim_buf_get_name(bufnr)

  if file_path == "" or not string.match(file_path, "%.ino$") then
    return
  end

  local sketch_dir = vim.fn.fnamemodify(file_path, ":h")
  local headers = {}
  local seen_headers = {}

  -- ── Collect lines from all source files recursively ──────────────────────
  -- Start with the live buffer content for the .ino (unsaved edits included)
  local all_lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)

  -- Then read every .h / .cpp / .c / .ino file in src/ and the sketch root,
  -- skipping the build/ directory to avoid scanning generated files.
  local source_globs = { "**/*.h", "**/*.hpp", "**/*.cpp", "**/*.c", "**/*.ino" }
  for _, glob in ipairs(source_globs) do
    local matches = vim.fn.globpath(sketch_dir, glob, 0, 1)
    for _, src_file in ipairs(matches) do
      -- Skip build artefacts and the .ino file itself (already read above)
      if not string.match(src_file, "/build/") and src_file ~= file_path then
        local f = io.open(src_file, "r")
        if f then
          for line in f:lines() do
            table.insert(all_lines, line)
          end
          f:close()
        end
      end
    end
  end

  -- ── Scan collected lines for angle-bracket #include directives ───────────
  -- Only angle-bracket includes are candidates for Arduino library detection.
  -- Quoted includes (#include "...") are always local source files — ignored.
  for _, line in ipairs(all_lines) do
    local header = string.match(line, '^%s*#%s*include%s*<([^>]+)>')
    if header then

      -- ── Gate 1: C++ / C standard library headers have no file extension ──
      -- e.g. <vector>, <algorithm>, <cstring>, <cstdlib>, <cassert>
      -- These are never Arduino libraries. Skip them entirely to avoid
      -- triggering false-positive searches in the library registry.
      if not string.match(header, "%.h$") and not string.match(header, "%.hpp$") then
        goto next_line
      end

      -- ── Gate 2: Known ESP32 core / Arduino built-in .h headers ───────────
      -- These ship with the ESP32 toolchain and are NOT user-installed libs.
      -- Keys are the exact filenames as they appear after the #include.
      local core_headers = {
        ["Arduino.h"]         = true,
        ["Wire.h"]            = true,
        ["SPI.h"]             = true,
        ["SoftwareSerial.h"]  = true,
        ["EEPROM.h"]          = true,
        ["Servo.h"]           = true,
        ["WiFi.h"]            = true,
        ["WiFiClient.h"]      = true,
        ["WiFiClientSecure.h"]= true,
        ["WebServer.h"]       = true,
        ["DNSServer.h"]       = true,
        ["ESPmDNS.h"]         = true,
        ["FS.h"]              = true,
        ["SD.h"]              = true,
        ["SPIFFS.h"]          = true,
        ["LittleFS.h"]        = true,
        ["Update.h"]          = true,
        ["Ticker.h"]          = true,
        ["pgmspace.h"]        = true,
        ["rom/rtc.h"]         = true,
        ["esp_system.h"]      = true,
        ["esp_log.h"]         = true,
        ["freertos/FreeRTOS.h"]= true,
        ["freertos/task.h"]   = true,
      }

      if core_headers[header] then goto next_line end

      -- ── Gate 3: Local project file in any subdirectory ───────────────────
      -- Catches any project header that happens to use angle brackets
      -- (e.g. a library vendored into src/).
      local local_matches = vim.fn.globpath(sketch_dir, "**/" .. header, 0, 1)
      if #local_matches > 0 then goto next_line end

      -- Passed all gates → candidate Arduino library header
      if not seen_headers[header] then
        seen_headers[header] = true
        table.insert(headers, header)
      end
    end
    ::next_line::
  end

  if #headers == 0 then
    resolve_and_write_yaml(sketch_dir, {})
    return
  end

  local function process_next(idx)
    if idx > #headers then
      resolve_and_write_yaml(sketch_dir, headers)
      return
    end

    local header = headers[idx]
    local lib_name = string.gsub(header, "%.h$", "")

    vim.fn.jobstart({"arduino-cli", "lib", "install", lib_name}, {
      on_exit = function(_, code)
        if code == 0 then
          process_next(idx + 1)
        else
          -- Fallback: search registry to match header to library name
          local search_stdout = {}
          vim.fn.jobstart({"arduino-cli", "lib", "search", lib_name, "--json"}, {
            on_stdout = function(_, data)
              if data then
                for _, line in ipairs(data) do
                  table.insert(search_stdout, line)
                end
              end
            end,
            on_exit = function()
              local raw_json = table.concat(search_stdout, "\n")
              local matched = false
              if raw_json ~= "" then
                local ok, parsed = pcall(vim.json.decode, raw_json)
                if ok and parsed and parsed.libraries and parsed.libraries[1] then
                  local best_match = parsed.libraries[1].name or (parsed.libraries[1].library and parsed.libraries[1].library.name)
                  if best_match then
                    matched = true
                    vim.fn.jobstart({"arduino-cli", "lib", "install", best_match}, {
                      on_exit = function()
                        process_next(idx + 1)
                      end
                    })
                  end
                end
              end
              if not matched then
                process_next(idx + 1)
              end
            end
          })
        end
      end
    })
  end

  process_next(1)
end


-- Initialize a new Arduino sketch project environment (sketch.yaml, .clangd, and build database)
local function init_ino_project(opts)
  local args = opts.fargs
  local profile_name = args[1] or "lolin_s2_mini"
  local fqbn = args[2] or "esp32:esp32:lolin_s2_mini"

  local current_buf = vim.api.nvim_get_current_buf()
  local file_path = vim.api.nvim_buf_get_name(current_buf)
  if file_path == "" or not string.match(file_path, "%.ino$") then
    vim.notify("Please run this command from an active Arduino (.ino) buffer.", vim.log.levels.ERROR)
    return
  end

  local sketch_dir = vim.fn.fnamemodify(file_path, ":h")
  local sketch_path = sketch_dir .. "/sketch.yaml"

  -- 1. Create sketch.yaml with the chosen profile
  local template = string.format([[# Arduino CLI project configuration
default_profile: %s
profiles:
  %s:
    fqbn: %s
    notes: Initialized project profile
    libraries: []
]], profile_name, profile_name, fqbn)

  local wf = io.open(sketch_path, "w")
  if wf then
    wf:write(template)
    wf:close()
    vim.notify("Created sketch.yaml with profile " .. profile_name, vim.log.levels.INFO)
  end

  -- 2. Find git root or default to sketch directory to place .clangd
  local project_root = vim.fs.root(sketch_dir, { ".git" }) or sketch_dir
  local clangd_path = project_root .. "/.clangd"

  -- Calculate relative build path for .clangd (e.g. "firmware/build" or "build")
  local build_rel = "build"
  if project_root ~= sketch_dir then
    local rel_path = string.sub(sketch_dir, string.len(project_root) + 2)
    build_rel = rel_path .. "/build"
  end

  local clangd_template = string.format([[CompileFlags:
  CompilationDatabase: %s
  Remove:
    - -mlongcalls
    - -fstrict-volatile-bitfields
    - -fno-tree-switch-conversion
]], build_rel)

  local cf = io.open(clangd_path, "w")
  if cf then
    cf:write(clangd_template)
    cf:close()
    vim.notify("Created .clangd referencing " .. build_rel, vim.log.levels.INFO)
  end

  -- 3. Run sync_ino_deps to install libraries and create build directory database
  sync_ino_deps(current_buf, file_path)
end

vim.api.nvim_create_user_command("InoInit", init_ino_project, {
  nargs = "*",
  complete = function()
    return { "lolin_s2_mini", "uno", "esp32", "esp32s3" }
  end
})

-- Register the custom Neovim command
vim.api.nvim_create_user_command("InoInstall", function()
  sync_ino_deps()
end, {})

-- Run InoInstall automatically when opening or saving any Arduino .ino file
vim.api.nvim_create_augroup("InoAutoInstall", { clear = true })
vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
  group = "InoAutoInstall",
  pattern = "*.ino",
  callback = function(ev)
    local bufnr = ev.buf
    local file_path = vim.api.nvim_buf_get_name(bufnr)
    -- Run with delay to avoid blocking startup/saving UI
    vim.defer_fn(function()
      if vim.api.nvim_buf_is_valid(bufnr) then
        local sketch_dir = vim.fn.fnamemodify(file_path, ":h")
        local sketch_path = sketch_dir .. "/sketch.yaml"
        if vim.fn.filereadable(sketch_path) == 0 then
          -- Auto-initialize project with default profile settings
          local profile_name = "lolin_s2_mini"
          local fqbn = "esp32:esp32:lolin_s2_mini"

          -- 1. Create default sketch.yaml
          local template = string.format([[# Arduino CLI project configuration
default_profile: %s
profiles:
  %s:
    fqbn: %s
    notes: Auto-initialized project profile
    libraries: []
]], profile_name, profile_name, fqbn)

          local wf = io.open(sketch_path, "w")
          if wf then
            wf:write(template)
            wf:close()
            vim.notify("Auto-initialized sketch.yaml with default ESP32 profile.", vim.log.levels.INFO)
          end

          -- 2. Find git root or default to sketch directory to place .clangd
          local project_root = vim.fs.root(sketch_dir, { ".git" }) or sketch_dir
          local clangd_path = project_root .. "/.clangd"

          local build_rel = "build"
          if project_root ~= sketch_dir then
            local rel_path = string.sub(sketch_dir, string.len(project_root) + 2)
            build_rel = rel_path .. "/build"
          end

          local clangd_template = string.format([[CompileFlags:
  CompilationDatabase: %s
  Remove:
    - -mlongcalls
    - -fstrict-volatile-bitfields
    - -fno-tree-switch-conversion
]], build_rel)

          local cf = io.open(clangd_path, "w")
          if cf then
            cf:write(clangd_template)
            cf:close()
            vim.notify("Auto-created .clangd referencing " .. build_rel, vim.log.levels.INFO)
          end
        end

        -- In both cases, run sync_ino_deps to sync libraries and compile database
        sync_ino_deps(bufnr, file_path)
      end
    end, 500)
  end,
})

