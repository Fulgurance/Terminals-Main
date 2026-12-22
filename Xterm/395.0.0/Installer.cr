class Target < ISM::Software
    
    def prepare
        super

        replaceFileText(path:       "#{buildPath}/termcap",
                        text:       ":tc=xterm-new:",
                        newText:    ":tc=xterm-new:kb=^?:")

        appendToFile( path:   "#{buildPath}/terminfo",
                        data:   "\tkbs=\\177,")
    end

    def configure
        super

        runConfigureCommand(arguments:      "--prefix=/usr          \
                                        --sysconfdir=/etc       \
                                        --localstatedir=/var    \
                                        --disable-static        \
                                        --with-app-defaults=/etc/X11/app-defaults",
                        path:           buildPath,
                        environment:    {"TERMINFO" => "/usr/share/terminfo"})
    end
    
    def build
        super

        runMakeCommand(path: buildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       buildPath)

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install-ti",
                    path:       buildPath)

        createDirectory(path: "#{stagedPath}usr/share/applications")

        copyFile(   path: "#{buildPath}*.desktop",
                    targetPath: "#{stagedPath}usr/share/applications/")
    end

end
