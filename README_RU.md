# screenfetch

screenfetch для Windows: сводка о системе рядом с логотипом.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.0 |
| category | system |
| bin | `screenfetch` |
| depends | [argp][] [cim][] [dt][] |
| license | MIT |

`screenfetch` печатает сводку о системе рядом с логотипом Windows: ОС, ядро, время работы, оболочку, разрешение, CPU, GPU, память, диск. `-n` без логотипа, `-N` без цвета, `-L` только логотип.

Пакет [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin) — Unix-подобного окружения для Windows на batch.

## Установка

```bat
batget install screenfetch
```

## Состояние

Работает. Код следует второму соглашению о вызове banix; вывод и коды выхода совпадают с первой версией. Каждая команда есть и одним файлом `.bat` в релизе.

## Лицензия

MIT, см. [LICENSE.md](LICENSE.md). English: [README.md](README.md).

[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
[cim]: https://github.com/slnknrr-dev/cim-lib-in-batchfile-for-pm_batget
[dt]: https://github.com/slnknrr-dev/dt-lib-in-batchfile-for-pm_batget
