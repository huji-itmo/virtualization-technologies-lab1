#import "report.typ": report
#import "title-page-template.typ": title-page

#show: report

#title-page(
  subject: "Теория виртуализации",
  work-type: "Лабораторная работа",
  work-number: "1",
  student-name: "Григорьев Давид Владимирович",
  student-group: "Р3415",
  reviewer-name: "к.т.н.,
  доцент
  Белозубов Александр Владимирович",
  city: "Санкт-Петербург",
  year: "2026",
)


#pagebreak()
#outline(title: [Содержание])
#pagebreak()

= Цель работы

Освоить навыки установки гостевых операционных систем в среде гипервизора
VirtualBox, настройку сетевых интерфейсов различных типов, создание снимков
состояния и управления виртуальными машинами через графический интерфейс и
командную строку.

= Ход работы

== Создание виртуальных машин

Был установлен гипервизор Oracle VirtualBox 7.2.16 (последняя версия
с официального сайта https://www.virtualbox.org) и VirtualBox Extension
Pack. С официальных
сайтов поставщиков ПО были скачаны дистрибутивы Windows 10
и Ubuntu 25.04.

#figure(
  image("screenshots/vbox-main.png", width: 100%),
  caption: [Главное окно Oracle VirtualBox Manager],
) <screenshot-vbox-main>

Обе ВМ в списке находятся в состоянии _Powered Off_; в панели _Details_
для выбранной машины видны её параметры (Ubuntu — ОЗУ 4096 МБ, 4 процессора).

Созданы две виртуальные машины:

- _WS_Grigorev_David_Vladimirovich_win_ — Windows 10, имя компьютера
  в гостевой ОС `389491win`;
- _WS_Grigorev_David_Vladimirovich_ubuntu_ — Ubuntu 25.04 (Plucky Puffin),
  имя компьютера в гостевой ОС `ubuntu389491`.

Для каждой ВМ были установлены следующие технические характеристики:

#table(
  columns: (auto, auto, auto),
  align: (left, center, center),
  table.hline(stroke: 1pt),
  [*Параметр*], [*Windows 10*], [*Ubuntu*],
  table.hline(stroke: 0.5pt),
  [CPU], [1], [4],
  [RAM], [2048 МБ], [4096 МБ],
  [Аудио], [включено], [включено],
  [Сетевой интерфейс], [1], [1],
  [Сетевое подключение], [Внутренняя сеть], [Внутренняя сеть],
  [Жёсткий диск (VDI)], [20 ГБ], [30 ГБ],
  table.hline(stroke: 1pt),
)

#figure(
  image("screenshots/vm-settings-system.png", width: 85%),
  caption: [Настройки ВМ Windows 10 — вкладка «Система», ОЗУ 2048 МБ],
) <screenshot-vm-settings-system>

Установка Windows 10 выполнена автоматическим режимом VirtualBox
(unattended installation): в дереве носителей машины подключён ISO-образ
автоматической установки, содержащий файл ответов, а после установки создан
динамически расширяемый жёсткий диск (VDI, 20 ГБ, SATA Port 0).

#figure(
  image("screenshots/vm-storage.png", width: 85%),
  caption: [Носители ВМ Windows 10: жёсткий диск VDI 20 ГБ и ISO-образ
    автоматической установки],
) <screenshot-vm-storage>

После создания ВМ в настройках сети был выбран тип подключения «Внутренняя
сеть», в оптический привод загружен ISO-образ дистрибутива, после чего
выполнена установка ОС.

#figure(
  image("screenshots/os-installation.png", width: 85%),
  caption: [Установка Windows 10 — этап «Installing Windows»],
) <screenshot-os-installation>

Имя компьютера в гостевой Windows задано как `389491win`.

#figure(
  image("screenshots/win-hostname.png", width: 70%),
  caption: [Имя компьютера и параметры Windows 10: устройство `389491win`,
    ОЗУ 2,00 ГБ, редакция Windows 10 Home 22H2],
) <screenshot-win-hostname>

== Установка дополнений гостевой ОС (Guest Additions)

После первой загрузки каждой ВМ были установлены «Дополнения гостевой ОС»
(Guest Additions 7.2.16). Для этого в меню _Устройства_ выбран пункт
«Подключить образ диска дополнений гостевой ОС…», после чего запущен
установщик внутри гостевой ОС (в Windows — `VBoxWindowsAdditions.exe`
с привода «CD Drive (D:) VirtualBox Guest Additions»).

#figure(
  image("screenshots/guest-additions.png", width: 80%),
  caption: [Установка Guest Additions 7.2.16 в Windows 10],
) <screenshot-guest-additions>

После установки Guest Additions стали доступны: динамическое изменение размера
окна, общий буфер обмена, а также общие папки.

= Настройка сетевых интерфейсов гостевых ОС

== Внутренняя сеть со статическими адресами

Тип подключения — «Внутренняя сеть» (Internal Network), имя сети `intnet`.
Тип подключения выбирается в настройках ВМ: Settings → Network → Adapter 1 →
Attached to. В VirtualBox 7.2 окно настроек имеет два режима, «Basic»
и «Expert» (переключатель внизу окна): в режиме «Basic» список Attached to
содержит только NAT и Bridged Adapter, поэтому перед выбором нужно
переключиться в режим «Expert». Гостевым ОС присвоены статические
IP-адреса:

- Windows 10 — `192.168.99.1`;
- Ubuntu — `192.168.99.2`.

Маска подсети — `255.255.255.0`, шлюз и адреса DNS-серверов не заданы.

#figure(
  image("screenshots/win-static-ip.png", width: 85%),
  caption: [Статический адрес 192.168.99.1 в свойствах TCP/IPv4 Windows 10],
) <screenshot-win-static-ip>

В гостевой Windows адрес задан вручную в свойствах протокола «Internet
Protocol Version 4 (TCP/IPv4)» адаптера Ethernet (Intel PRO/1000 MT Desktop):
IP address = `192.168.99.1`, Subnet mask = `255.255.255.0`; поля «Default
gateway» и адресов DNS-серверов оставлены пустыми. Так как шлюза в сети нет,
Windows помечает подключение как _Unidentified network_.

#figure(
  image("screenshots/ubuntu-static-ip.png", width: 85%),
  caption: [Статический адрес 192.168.99.2/24 в nmtui (Ubuntu)],
) <screenshot-ubuntu-static-ip>

В гостевой Ubuntu параметры интерфейса `enp0s3` (профиль `netplan-enp0s3`)
заданы через `sudo nmtui` → «Изменить подключение»: конфигурация IPv4 —
«Вручную», адрес `192.168.99.2/24`.

=== Проверка соединения ping

С помощью команды `ping` проверено сетевое соединение:

#table(
  columns: (auto, auto, auto),
  align: (left, center, center),
  table.hline(stroke: 1pt),
  [*Источник*], [*Назначение*], [*Результат*],
  table.hline(stroke: 0.5pt),
  [389491win], [192.168.99.2 (Ubuntu)], [Успешно],
  [ubuntu389491], [192.168.99.1 (Windows)], [Успешно],
  [389491win], [8.8.8.8], [Недоступен],
  [389491win], [itmo.ru], [Недоступен],
  table.hline(stroke: 1pt),
)

#figure(
  image("screenshots/ping-win-to-ubuntu.png", width: 90%),
  caption: [Проверка связи из Windows 10: `ping 192.168.99.2`],
) <screenshot-ping-win-to-ubuntu>

#figure(
  image("screenshots/ping-ubuntu-to-win.png", width: 90%),
  caption: [Проверка связи из Ubuntu: `ping -c 4 192.168.99.1`],
) <screenshot-ping-ubuntu-to-win>

В обе стороны получены ответы на все четыре запроса (0% потерь).

Чтобы ping проходил и в направлении Ubuntu → Windows, в гостевой Windows
разрешён входящий ICMP-запрос: `Win+R` → `wf.msc` → _Inbound Rules_ → найти
правило «File and Printer Sharing (Echo Request - ICMPv4-In)» → _Enable Rule_.
Без этой правки обратный ping не проходит, так как у адаптера внутренней сети
нет шлюза, Windows помечает такую сеть как «Unidentified network» и применяет
профиль Public, в котором входящие ICMP-запросы запрещены по умолчанию.

#figure(
  image("screenshots/win-firewall.png", width: 85%),
  caption: [Входящее правило «File and Printer Sharing (Echo Request -
    ICMPv4-In)» включено в файрволе Windows 10],
) <screenshot-win-firewall>

Внутренняя сеть изолирует ВМ от хоста и внешнего мира — пинги ходят только
между ВМ внутри одной внутренней сети. Доступа к внешним ресурсам (в том
числе к Интернету) нет, так как в этом режиме отсутствует маршрутизация
наружу.

== Настройка автоматического получения адресов

В меню _Файл_ → _Менеджер сетей хоста_ (Ctrl+H) виден адаптер `vboxnet0`
с адресом `192.168.99.1/24`; DHCP-сервер для него включён (_Enabled_).

#figure(
  image("screenshots/host-network-manager.png", width: 90%),
  caption: [Менеджер сетей хоста: адаптер vboxnet0, 192.168.99.1/24,
    DHCP включён],
) <screenshot-host-network-manager>

Для этого адаптера заданы параметры DHCP-сервера: Server Address
`192.168.99.100`, Server Mask `255.255.255.0`, Lower Address Bound
`192.168.99.10`, Upper Address Bound `192.168.99.77`.

#figure(
  image("screenshots/host-network-dhcp.png", width: 90%),
  caption: [Параметры DHCP-сервера адаптера vboxnet0],
) <screenshot-host-network-dhcp>

В настройках ВМ тип подключения изменён на «Виртуальный адаптер хоста»
(Host-only Adapter, `vboxnet0`), в гостевых ОС включено автоматическое
получение адреса. В гостевой Ubuntu, помимо статического адреса
`192.168.99.2/24`, на интерфейсе `enp0s3` появился второй адрес
`192.168.99.10/24` — аренда DHCP-сервера со сроком 485 с.

#figure(
  image("screenshots/dhcp-address.png", width: 90%),
  caption: [Адрес 192.168.99.10, полученный по DHCP (Ubuntu, `ip a`)],
) <screenshot-dhcp-address>

Соединение между ВМ и хостом работоспособно.

== Настройка NAT

Тип подключения в настройках ВМ изменён на _NAT_. В этом режиме каждая
гостевая ОС работает в собственном изолированном NAT-стеке VirtualBox,
поэтому обе ВМ получили *один и тот же* адрес `10.0.2.15` (шлюз `10.0.2.2`).

#figure(
  image("screenshots/nat-address.png", width: 90%),
  caption: [Адрес 10.0.2.15 и шлюз 10.0.2.2 в режиме NAT],
) <screenshot-nat-address>

Режим NAT позволяет гостевой ОС выходить в Интернет через хост, но изолирует
гостевые машины друг от друга напрямую. Адрес `10.0.2.15` у каждой ВМ свой
собственный, в её собственной NAT-сети, поэтому команда `ping 10.0.2.15`
обращается к самой машине-источнику и завершается успешно — признаком связи
между ВМ это не является. Чтобы убедиться в изоляции, вторую ВМ выключают
и повторяют ping: ответы приходят и в этом случае, то есть отвечает сама
машина, а не соседняя.

#figure(
  image("screenshots/nat-ping-fail.png", width: 90%),
  caption: [Ping на адрес 10.0.2.15 при выключенной второй ВМ],
) <screenshot-nat-ping-fail>

В то же время доступ к внешним ресурсам (например, https://www.itmo.ru)
присутствует.

== Настройка NAT Network (Сеть NAT)

В менеджере сетей хоста (Ctrl+H) → вкладка «NAT Networks» создана сеть
`NatNetwork` с адресом `10.45.33.0/24` и включённым DHCP-сервером. Дополнительно
к префиксу задаётся только признак DHCP: адрес шлюза `10.45.33.1` VirtualBox
назначает сам. В настройках каждой ВМ тип подключения изменён на «Сеть NAT»
и выбрано имя `NatNetwork`.

#figure(
  image("screenshots/nat-network-settings.png", width: 90%),
  caption: [Сеть NatNetwork 10.45.33.0/24 в менеджере сетей хоста],
) <screenshot-nat-network-settings>

После обновления параметров сети гостевые ОС получили адреса из диапазона
`10.45.33.x`.

#figure(
  image("screenshots/natnetwork-address.png", width: 90%),
  caption: [Адрес 10.45.33.4 и шлюз 10.45.33.1 в сети NatNetwork],
) <screenshot-natnetwork-address>

=== Проверка в NatNetwork

#table(
  columns: (auto, auto, auto),
  align: (left, center, center),
  table.hline(stroke: 1pt),
  [*Источник*], [*Назначение*], [*Результат*],
  table.hline(stroke: 0.5pt),
  [389491win], [ubuntu389491], [Успешно],
  [ubuntu389491], [389491win], [Успешно],
  [389491win], [itmo.ru], [Успешно],
  table.hline(stroke: 1pt),
)

#figure(
  image("screenshots/natnetwork-ping.png", width: 90%),
  caption: [Взаимный ping в NatNetwork: Windows 10.45.33.10 и Ubuntu
    10.45.33.11],
) <screenshot-natnetwork-ping>

Адреса в сети выдаются DHCP-сервером, поэтому в разных опытах они
различаются (в кадре выше — `10.45.33.10` у Windows и `10.45.33.11`
у Ubuntu).

В отличие от обычного NAT, режим «Сеть NAT» позволяет ВМ внутри одной сети
взаимодействовать друг с другом и при этом иметь доступ к внешним ресурсам
через NAT.

=== Дополнительная сеть NatNetwork1

Создана сеть `NatNetwork1` с адресом `10.22.77.0/24` (DHCP-сервер включён,
адреса выдаются начиная с `10.22.77.20`). Для ВМ
_WS_Grigorev_David_Vladimirovich_ubuntu_ в настройках сети выбрана
`NatNetwork1`.

#figure(
  image("screenshots/natnetwork1-settings.png", width: 90%),
  caption: [Сети NatNetwork и NatNetwork1 в менеджере сетей хоста],
) <screenshot-natnetwork1-settings>

После обновления параметров сети Ubuntu получила адрес из диапазона
`10.22.77.x`, в то время как Windows осталась в `10.45.33.x`. Пинг между ВМ
стал недоступен — машины находятся в разных NAT-сетях.

#figure(
  image("screenshots/natnetwork1-ping-fail.png", width: 90%),
  caption: [Разные подсети и неудачный ping: Windows 10.45.33.10 и Ubuntu
    10.22.77.20],
) <screenshot-natnetwork1-ping-fail>

= Создание снимков системы (Snapshots)

== Снимок «Новая винда»

Запущена ВМ _WS_Grigorev_David_Vladimirovich_win_. В меню _Машина_ →
_Сделать снимок состояния_ создан снимок с именем «Новая винда».

#figure(
  image("screenshots/snapshot-new-os.png", width: 80%),
  caption: [Снимок «Новая винда» в панели Snapshots],
) <screenshot-snapshot-new-os>

== Установка Yandex Browser и снимок «винда+яндес»

В гостевой ОС Windows 10 установлен Yandex Browser. После установки создан
снимок с именем «винда+яндес».

#figure(
  image("screenshots/snapshots-list.png", width: 80%),
  caption: [Список снимков: «Новая винда» и «винда+яндес»],
) <screenshot-snapshots-list>

== Восстановление снимка и установка МойОфис

Выполнено восстановление снимка «Новая винда» — система вернулась
в состояние без Yandex Browser. После этого установлено ПО «МойОфис» (скачан
с https://myoffice.ru): на рабочем столе появились ярлыки редакторов
«МойОфис Текст», «МойОфис Таблица» и «МойОфис Презентации».

#figure(
  image("screenshots/myoffice-install.png", width: 80%),
  caption: [Ярлыки «МойОфис» в гостевой ОС Windows 10],
) <screenshot-myoffice-install>

Создан снимок «винда+мойофис».

#figure(
  image("screenshots/snapshots-three.png", width: 80%),
  caption: [Три снимка состояния],
) <screenshot-snapshots-three>

Затем восстановлен снимок «винда+яндес» — система вернулась
в состояние с Yandex Browser и без МойОфис.

= Общая папка и буфер обмена

== Создание общей папки

На хосте подготовлена папка
`/home/huji/dev/virtualization-technologies/virtualization-technologies-lab1/win-mount`.
В настройках ВМ она добавлена как общая папка `win-mount` (раздел _Global
Folders_) с полным доступом (_Access_ = Full), автоматическим монтированием
(_Auto Mount_ = Yes) и точкой монтирования `host-mount`.

#figure(
  image("screenshots/shared-folder-settings.png", width: 85%),
  caption: [Общая папка win-mount в настройках ВМ],
) <screenshot-shared-folder-settings>

В гостевой Windows общая папка смонтирована как сетевой диск `Z:`
с сетевым путём `\\VBoxSvr\win-mount`.

#figure(
  image("screenshots/shared-folder-mounted.png", width: 85%),
  caption: [Общая папка win-mount как диск Z: в Windows и та же папка на хосте],
) <screenshot-shared-folder-mounted>

Совпадение содержимого проверено: созданный на хосте файл
`win-mount/skibob.txt.txt` открыт в гостевой Windows в Блокноте.

== Настройка общего буфера обмена

В меню _Устройства_ → _Общий буфер обмена_ каждой ВМ включён режим
«Двунаправленный» (требует установленных Guest Additions).

#figure(
  image("screenshots/clipboard-settings.png", width: 85%),
  caption: [Настройка общего буфера обмена],
) <screenshot-clipboard-settings>

= Работа с командной строкой VBoxManage

Для управления ВМ из командной строки использована утилита `VBoxManage`.

=== Просмотр списка зарегистрированных ВМ

```bash
vboxmanage list vms
```

Пример вывода:

```
"WS_Grigorev_David_Vladimirovich_win" {c70bd625-4b06-449b-8d44-8cddde350533}
"WS_Grigorev_David_Vladimirovich_ubuntu" {7ed30155-b29d-44b8-bffa-d3e742132408}
```

#figure(
  image("screenshots/vboxmanage-list-vms.png", width: 90%),
  caption: [Список зарегистрированных ВМ],
) <screenshot-vboxmanage-list-vms>

=== Запуск ВМ из командной строки

```bash
vboxmanage startvm WS_Grigorev_David_Vladimirovich_ubuntu
```

Или через UUID:

```bash
vboxmanage startvm 7ed30155-b29d-44b8-bffa-d3e742132408
```

=== Просмотр запущенных ВМ

```bash
vboxmanage list runningvms
```

Пример вывода:

```
"WS_Grigorev_David_Vladimirovich_win" {c70bd625-4b06-449b-8d44-8cddde350533}
"WS_Grigorev_David_Vladimirovich_ubuntu" {7ed30155-b29d-44b8-bffa-d3e742132408}
```

#figure(
  image("screenshots/vboxmanage-running-vms.png", width: 90%),
  caption: [Список запущенных ВМ],
) <screenshot-vboxmanage-running-vms>

=== Информация о ВМ

```bash
vboxmanage showvminfo WS_Grigorev_David_Vladimirovich_ubuntu
```

Начало вывода:

```
Name:            WS_Grigorev_David_Vladimirovich_ubuntu
Encryption:      disabled
Groups:          /
Platform Architecture: x86
Guest OS:        Ubuntu 25.04 (Plucky Puffin) (64-bit)
UUID:            7ed30155-b29d-44b8-bffa-d3e742132408
Config file:     /home/huji/VirtualBoxVMs/WS_Grigorev_David_Vladimirovich_ubuntu/WS_Grigorev_David_Vladimirovich_ubuntu.vbox
Snapshot folder: /home/huji/VirtualBoxVMs/WS_Grigorev_David_Vladimirovich_ubuntu/Snapshots
Memory size:     4096MB
VRAM size:       16MB
```

#figure(
  image("screenshots/vboxmanage-showvminfo.png", width: 90%),
  caption: [Начало вывода `vboxmanage showvminfo`],
) <screenshot-vboxmanage-showvminfo>

=== Скрипты запуска

Созданы скрипты для быстрого запуска и корректного выключения обеих ВМ.

`start-lab.sh` — запуск обеих ВМ:

```bash
vboxmanage startvm WS_Grigorev_David_Vladimirovich_win
vboxmanage startvm WS_Grigorev_David_Vladimirovich_ubuntu
```

`stop-lab.sh` — выключение обеих ВМ:

```bash
vboxmanage controlvm WS_Grigorev_David_Vladimirovich_win poweroff
vboxmanage controlvm WS_Grigorev_David_Vladimirovich_ubuntu acpipowerbutton
```

Для Windows-ВМ используется `poweroff` (жёсткое выключение), для Ubuntu —
`acpipowerbutton` (нажатие кнопки питания через ACPI).

#figure(
  image("screenshots/vboxmanage-scripts.png", width: 90%),
  caption: [Скрипты `start-lab.sh` и `stop-lab.sh`],
) <screenshot-vboxmanage-scripts>

= Заключение

В ходе лабораторной работы были выполнены следующие задачи:

1. Установлены и настроены две гостевые ОС (Windows 10 и Ubuntu 25.04)
   в среде VirtualBox.
2. Освоены различные типы сетевого подключения: внутренняя сеть,
   виртуальный адаптер хоста, NAT, NAT Network.
3. Настроены статические и DHCP-адреса, проверена связность между
   гостевыми ОС и доступ к внешним ресурсам.
4. Созданы и восстановлены снимки состояния системы; продемонстрирована
   возможность возврата к предыдущему состоянию.
5. Настроена общая папка и двунаправленный общий буфер обмена (требуют Guest
   Additions).
6. Освоены команды VBoxManage для управления ВМ из командной строки.
7. Созданы скрипты автоматизации запуска и остановки ВМ.

#pagebreak()
= Дополнительное задание: добавление диска G в Windows

*Задание:* добавить к виртуальной машине Windows дополнительный виртуальный
жёсткий диск и назначить ему в гостевой ОС букву G.

== Выполнение

В настройках носителей виртуальной машины
`WS_Grigorev_David_Vladimirovich_win` к контроллеру SATA подключён
дополнительный диск `win_g_drive.vdi` объёмом 5 ГБ. Диск имеет формат VDI
с фиксированным выделением места и подключён к порту SATA 2.

#figure(
  image("screenshots/win-g-drive-storage.png", width: 100%),
  caption: [Подключение дополнительного виртуального диска к Windows-ВМ],
) <screenshot-win-g-drive-storage>

В гостевой Windows дополнительному тому назначена буква G. Том отображается
в Проводнике как `New Volume (G:)` и доступен для хранения файлов.

#figure(
  image("screenshots/win-g-drive-capacity.png", width: 100%),
  caption: [Том G в Проводнике Windows: объём 4,98 ГБ, свободно 4,95 ГБ],
) <screenshot-win-g-drive-explorer>

Таким образом, дополнительный виртуальный диск подключён к Windows-ВМ
и доступен в гостевой ОС под буквой G. Задание выполнено.
