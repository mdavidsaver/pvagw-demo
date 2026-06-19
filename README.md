# P4P SPVA Gateway Demo

Demonstrates a PVA IOC and client on different sub-nets.
No routing between sub-nets.
Connected through a p4p.gw gateway instance.

Traffic between the GW and Client are secured.
A `pvacms` instance also runs on the BL subnet.

```
    ACC             BL
10.42.0.0/24 | 10.44.0.0/24
IOC   <->   GW   <->  Client
                  |
                  V
                 CMS
```

## Running

Tested with:

- podman 5.4.2
- podman-compose 1.3.0

Circa Debian 13.

As a regular user run:

```sh
podman compose build
# ... get a coffee ...
podman compose up -d
```

Verification

```sh
podman compose logs -f bl
...
acc:magic
    value double = 19
...
```

and

```sh
podman compose exec bl pvxinfo -d acc:magic
...
# TLS x509:fb88c2f1:1912088780099443393:Demo Authority/gw@10.44.0.3:5076
acc:magic from 10.44.0.3:5076
struct "epics:nt/NTScalar:1.0" {
...
```

Seeing `...Demo Authority/gw...` shows show this client sees the gateway __server__ identity.

## Cleanup

In order of increasing cleanliness (and destructiveness).

To simply stop all related container instances:

```sh
podman compose down
```

All persistent data is stored under `./persist` in the git clone.

To reset the state:

```sh
podman unshare rm -rf ./persist
```

To delete the complete image, and the leftovers from any failed builds:

```sh
podman rmi localhost/spva:latest
podman image prune
```

To delete all podman related files in `$HOME` (__caution__):

```sh
podman system reset
```
