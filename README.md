# P4P SPVA Gateway Demo

Demonstrates two PVA IOCs on different sub-nets.
No routing between sub-nets.
Connected through a p4p.gw gateway instance configured to allow BL to access ACC PVs.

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
podman compose exec bl1 pvxmonitor acc:beam:quality bl1:beam:quality bl1:gap:req acc:b1:gap:req
...
```

1. `acc:beam:quality` is a accelerator published "quality"
2. ... `bl1:beam:quality` as monitored on BL side
3. `bl1:gap:req` requested gap
4. ... `acc:b1:gap:req` as PUT to the ACCEL side.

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

## Testing

Things to try:

Access IOC consoles

```
podman compose exec acc telnet localhost 5000

podman compose exec bl1 telnet localhost 5000
```

## State

The `setup` "service" creates the following files, all under `persist/`.

```sh
$ podman unshare find persist -type f
```

```
# keyring for 'gw' account
persist/gw/secret.p12
# flag to indicate successful creation
persist/gw/ready

# keyring for 'bl1' account
persist/bl1/secret.p12
persist/bl1/ready

# keyring for "admin" account, authorized to approve/reject new credentials
persist/cms/config/pva/1.5/admin.p12

# Root Cert. Authority keyring
persist/cms/config/pva/1.5/cert_auth.p12

# CMS service keyring
persist/cms/config/pva/1.5/pvacms.p12

# CMS access control list.  "admin" appears here
persist/cms/config/pva/1.5/pvacms.acf

# CMS service state.  sqlite3
persist/cms/data/pva/1.5/certs.db
```

