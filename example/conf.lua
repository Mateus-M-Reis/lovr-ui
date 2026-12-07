function lovr.conf(t)
  t.window.title = 'UI — exemplo'
  t.window.width = 1280
  t.window.height = 720
  t.window.resizable = true
  t.window.vsync = 1
  t.window.fullscreen = os.getenv('ETZ_FULLSCREEN') == '1'
end
