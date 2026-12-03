# screenfetch

screenfetch for Windows: a system summary beside a logo.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.1 |
| category | system |
| bin | `screenfetch` |
| depends | [argp][] [cim][] [dt][] |
| license | MIT |

`screenfetch` prints the system beside a Windows logo: OS, kernel, uptime, shell, resolution, CPU, GPU, RAM, disk. `-n` leaves the logo out, `-N` the colors, `-L` prints only the logo.

A package of [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin), a Unix-like userland for Windows written in batch.

## Install

```bat
batget install screenfetch
```

## Status

Works. The code follows the second banix calling convention; output and exit codes match the first version. Every command also comes as one `.bat` file in the release.

## License

MIT, see [LICENSE.md](LICENSE.md). По-русски: [README_RU.md](README_RU.md).

[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
[cim]: https://github.com/slnknrr-dev/cim-lib-in-batchfile-for-pm_batget
[dt]: https://github.com/slnknrr-dev/dt-lib-in-batchfile-for-pm_batget
