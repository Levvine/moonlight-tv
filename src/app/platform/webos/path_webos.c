#include "util/path.h"

#include <SDL.h>

char *path_assets() {
    const char *basedir = SDL_getenv("HOME");
    return path_join(basedir, "assets");
}

char *path_pref(bool *persistent) {
    const char *basedir = SDL_getenv("HOME");
    char *confdir = path_join(basedir, "lab-conf");
    if (path_dir_ensure(confdir) == -1) {
        free(confdir);
        confdir = strdup("/tmp/com.levvine.moonlight/conf");
        path_dir_ensure(confdir);
        *persistent = false;
    } else {
        *persistent = true;
    }
    return confdir;
}

char *path_cache() {
    const char *basedir = SDL_getenv("HOME");
    char *cachedir = path_join(basedir, "lab-cache");
    if (path_dir_ensure(cachedir) == -1) {
        free(cachedir);
        cachedir = strdup("/tmp/com.levvine.moonlight/cache");
        path_dir_ensure(cachedir);
    }
    return cachedir;
}