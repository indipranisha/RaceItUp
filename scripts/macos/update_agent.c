// RaceItUp's macOS download helper. Installation and signature verification
// remain in the game. Only fetch a feed or a versioned Mac release from GitHub.
#include <curl/curl.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define RELEASES "https://github.com/indipranisha/RaceItUp/releases/"
#define FEED RELEASES "latest/download/RaceItUp-update.json?check="
#define PACKAGE RELEASES "download/v"

struct output {
    FILE *file;
    size_t remaining;
};

static size_t write_chunk(char *bytes, size_t size, size_t count, void *ctx) {
    struct output *out = ctx;
    if (!size || count > out->remaining / size) return 0;
    size_t n = fwrite(bytes, 1, size * count, out->file);
    out->remaining -= n;
    return n;
}

static int allowed(const char *url, long limit) {
    if (strncmp(url, FEED, strlen(FEED)) == 0) {
        const char *stamp = url + strlen(FEED);
        return limit == 16384 && *stamp && !stamp[strspn(stamp, "0123456789")];
    }
    if (strncmp(url, PACKAGE, strlen(PACKAGE)) != 0) return 0;
    const char *v = url + strlen(PACKAGE);
    for (int i = 0; i < 3; ++i) {
        size_t digits = strspn(v, "0123456789");
        if (!digits || digits > 6) return 0;
        v += digits;
        if (i < 2 && *v++ != '.') return 0;
    }
    return strcmp(v, "/RaceItUp-macOS.zip") == 0;
}

static CURLcode fetch(const char *url, long timeout, struct output *out) {
    CURL *client = curl_easy_init();
    if (!client) return CURLE_FAILED_INIT;
    struct curl_slist *headers = curl_slist_append(NULL, "Cache-Control: no-cache");
    CURLcode result = CURLE_OUT_OF_MEMORY;
    if (!headers) goto cleanup;
#define SET(option, value) do { result = curl_easy_setopt(client, option, value); if (result) goto cleanup; } while (0)
    SET(CURLOPT_URL, url);
    SET(CURLOPT_USERAGENT, "RaceItUp Update Agent (macOS)");
    SET(CURLOPT_HTTPHEADER, headers);
    // These bitmask options also work with the libcurl shipped on older Macs.
    SET(CURLOPT_PROTOCOLS, (long)CURLPROTO_HTTPS);
    SET(CURLOPT_REDIR_PROTOCOLS, (long)CURLPROTO_HTTPS);
    SET(CURLOPT_FOLLOWLOCATION, 1L);
    SET(CURLOPT_MAXREDIRS, 5L);
    SET(CURLOPT_FAILONERROR, 1L);
    SET(CURLOPT_CONNECTTIMEOUT, 6L);
    SET(CURLOPT_TIMEOUT, timeout);
    SET(CURLOPT_MAXFILESIZE, (long)out->remaining);
    SET(CURLOPT_WRITEFUNCTION, write_chunk);
    SET(CURLOPT_WRITEDATA, out);
#undef SET
    result = curl_easy_perform(client);
    long status = 0;
    if (result == CURLE_OK &&
        (curl_easy_getinfo(client, CURLINFO_RESPONSE_CODE, &status) || status != 200))
        result = CURLE_HTTP_RETURNED_ERROR;
cleanup:
    curl_easy_cleanup(client);
    curl_slist_free_all(headers);
    return result;
}

int main(int argc, char **argv) {
    if (argc != 5) return 2;
    const char *url = argv[1], *path = argv[2];
    char *end;
    long limit = strtol(argv[3], &end, 10);
    if (*end || limit < 1 || limit > 1073741824 || !allowed(url, limit)) return 2;
    long timeout = strtol(argv[4], &end, 10);
    if (*end || timeout < 1 || timeout > 1800) return 2;
    if (curl_global_init(CURL_GLOBAL_DEFAULT)) return 1;
    int success = 0;
    for (int attempt = 0; attempt < 2; ++attempt) {
        int fd = open(path, O_WRONLY | O_CREAT | O_EXCL | O_NOFOLLOW, 0600);
        if (fd < 0) break;
        struct output out = {fdopen(fd, "wb"), (size_t)limit};
        if (!out.file) {
            close(fd);
            unlink(path);
            break;
        }
        CURLcode result = fetch(url, timeout, &out);
        success = fclose(out.file) == 0 && result == CURLE_OK;
        if (success) break;
        unlink(path);
        if (result == CURLE_WRITE_ERROR || result == CURLE_FILESIZE_EXCEEDED) break;
        if (!attempt) sleep(1);
    }
    curl_global_cleanup();
    return success ? 0 : 1;
}
