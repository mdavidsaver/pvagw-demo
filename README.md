# P4P Dual Gateway Demo

Demonstrates a PVA IOC and client on different sub-nets,
with a third "DMZ" sub-net in between.
No routing between sub-nets.
Connected by a pair of gateways.

```
    ACC            DMZ           BL
10.42.0.0/24 | 10.43.0.0/24 | 10.44.0.0/24
IOC   <->   GW1     <->    GW2    <->  Client
```

## Running

Tested with:

- podman 5.4.2
- podman-compose 1.3.0

```sh
podman compose up
```
