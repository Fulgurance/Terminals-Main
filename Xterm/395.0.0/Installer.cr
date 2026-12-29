class Target < ISM::Software
    
    def prepare
        super

        replaceFileText(path:       "#{sourcePath}/termcap",
                        text:       ":tc=xterm-new:",
                        newText:    ":tc=xterm-new:kb=^?:")

        appendToFile( path:   "#{sourcePath}/terminfo",
                        data:   "\tkbs=\\177,")
    end

    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr          \
                                 --sysconfdir=/etc       \
                                 --localstatedir=/var    \
                                 --disable-static        \
                                 --with-app-defaults=/etc/X11/app-defaults",
                     path: inSourceBuildPath,
                     environment: {"TERMINFO" => "/usr/share/terminfo"})
    end
    
    def build
        super

        runMakeCommand(path: inSourceBuildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       inSourceBuildPath)

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install-ti",
                    path:       inSourceBuildPath)

        createDirectory(path: "#{stagedPath}usr/share/applications")

        copyFile(   path: "#{inSourceBuildPath}*.desktop",
                    targetPath: "#{stagedPath}usr/share/applications/")
    end

end
