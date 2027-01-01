hl.on("hyprland.start", function()
    -- hyprsunset.service arranca con cualquier sesión gráfica y chocaría con la luz nocturna de
    -- Noctalia. Solo `stop`: sigue habilitado para la sesión de ML4W.
    -- En la prueba anidada (probar.sh) no se toca: ahí mandan los servicios de la sesión real.
    if not os.getenv("PRUEBA_ANIDADA") then
        hl.exec_cmd("systemctl --user stop hyprsunset.service")
    end
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Ice 24")
    -- Sin la marca de mismo-escritorio.lua: la heredaría todo lo que abras desde el lanzador, y acabaría
    -- siempre en el escritorio de la primera ventana que abriste con él.
    hl.exec_cmd("env -u HL_INITIAL_WORKSPACE_TOKEN noctalia")
end)
