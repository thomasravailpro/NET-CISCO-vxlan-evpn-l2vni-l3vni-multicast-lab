# IP plan

## Switches

All the switches are in AS 123 and in OSPF area 0.

| Switch | `loopback0` | Role |
|---|---|---|
| `SPINE1` | `1.1.1.1/32` | Route reflector and PIM rendezvous point |
| `LEAF1` | `2.2.2.2/32` | VTEP |
| `LEAF2` | `3.3.3.3/32` | VTEP |

These are public addresses, used here only because the lab is isolated.

## Fabric links

| Subnet | Spine side | Leaf side |
|---|---|---|
| `192.168.12.0/24` | `SPINE1` Eth1/1 `.1` | `LEAF1` Eth1/1 `.2` |
| `192.168.13.0/24` | `SPINE1` Eth1/2 `.1` | `LEAF2` Eth1/1 `.3` |

## VLANs, VNIs and groups

| VLAN | VNI | Subnet | Gateway | Multicast group |
|---|---|---|---|---|
| 10 | L2VNI `10010` | `172.16.10.0/24` | `172.16.10.254` | `239.1.1.10` |
| 20 | L2VNI `10020` | `172.16.20.0/24` | `172.16.20.254` | `239.1.1.20` |
| 1020 | L3VNI `50001` | None | None | None |

The three SVIs are in VRF `SERVEURS`, on both leaves. The gateways use the anycast MAC address `0000.2222.3333`.

| VRF `SERVEURS` | `LEAF1` | `LEAF2` |
|---|---|---|
| RD | `1:1` | `2:2` |
| Route target (automatic, AS:VNI) | `123:50001` | `123:50001` |

## Hosts

| Host | Port | VLAN | Address |
|---|---|---|---|
| `H1` | `LEAF1` Eth1/2 | 10 | `172.16.10.1/24` |
| `HOST22` | `LEAF1` Eth1/3 | 20 | `172.16.20.22/24` |
| `HOST11` | `LEAF2` Eth1/2 | 10 | `172.16.10.11/24` |
| `H2` | `LEAF2` Eth1/3 | 20 | `172.16.20.1/24` |
