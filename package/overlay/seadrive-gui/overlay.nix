final: prev: {
  # Drop the FUSE 3 workaround once nixpkgs supports it, keeping HTTP/3.
  seadrive-fuse =
    (prev.seadrive-fuse.override { fuse = final.fuse3; }).overrideAttrs
      (old: {
        patches = (old.patches or [ ]) ++ [
          # https://github.com/haiwen/seadrive-fuse/pull/30
          (final.fetchurl {
            url = "https://github.com/paolostivanin/seadrive-fuse/commit/3f51f134bc574ea04d02471740ab0cad2ff38ace.patch";
            hash = "sha256-lmDl6XDVaL5Vy7SGhEYpDEwI2aX/4M5WXJhONuNZ9lU=";
          })
        ];
        nativeBuildInputs = final.lib.remove final.fuse3 old.nativeBuildInputs;
        buildInputs = old.buildInputs ++ [ final.fuse3 ];
        meta = old.meta // {
          broken = false;
        };

        # SeaDrive resets curl handles between requests. Prefer HTTP/3 on
        # each direct HTTPS request, with fallback to HTTP/2 or HTTP/1.1.
        postPatch = (old.postPatch or "") + ''
          substituteInPlace src/http-tx-mgr.c --replace-fail \
            'set_proxy (curl, is_https);' \
            'set_proxy (curl, is_https);
              if (is_https && !seaf->use_http_proxy)
                  curl_easy_setopt(curl, CURLOPT_HTTP_VERSION, CURL_HTTP_VERSION_3);'
        '';
      });

  seadrive-gui = prev.seadrive-gui.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      # Match the wrapped binary in the single-instance check so a second
      # GUI launch cannot kill and restart the first instance's daemon.
      substituteInPlace src/main.cpp --replace-fail \
        'const char *appName = "seadrive-gui";' \
        'const char *appName = ".seadrive-gui-wrapped";'

      substituteInPlace src/daemon-mgr.cpp src/seadrive-gui.cpp --replace-fail \
        'QProcess::execute("fusermount",' \
        'QProcess::execute("fusermount3",'
    '';
  });
}
