# Architecture

![Lab topology](images/topology.svg)

## 1. Role of each protocol

| Protocol | Role | Where |
|---|---|---|
| OSPF | Announces the loopbacks, used by BGP and by the VXLAN tunnels | All the switches |
| iBGP EVPN | Exchanges the MAC and IP addresses of the hosts | Leaves, through the route reflector `SPINE1` |
| PIM sparse mode | Carries the BUM traffic: broadcast, unknown unicast, multicast | All the switches, `SPINE1` is the rendezvous point |
| VXLAN | Carries the host traffic between the leaves | `LEAF1` and `LEAF2` |

`SPINE1` has no VLAN, no VRF and no VNI. It routes the VXLAN packets on their outer address.

## 2. L2VNI and L3VNI

| VNI | Linked to | Used for |
|---|---|---|
| L2VNI `10010`, `10020` | A VLAN | Traffic inside the VLAN, between two leaves |
| L3VNI `50001` | VRF `SERVEURS` | Traffic routed between the VLANs |

The L3VNI needs a VLAN (`1020`) and an SVI. This SVI has no address: `ip forward` is enough. The L3VNI has no multicast group, because it only carries routed unicast traffic.

## 3. Same VLAN: H1 to HOST11

1. `H1` sends an ARP request in broadcast. `LEAF1` learns its MAC address and announces it in an EVPN type 2 route.
2. `LEAF1` sends the request once, in VXLAN, to group `239.1.1.10`. `SPINE1` forwards it to the leaves that joined the group.
3. `LEAF2` sends the request on its VLAN 10 ports, and `HOST11` replies.
4. `LEAF2` knows from BGP that `H1` is behind `2.2.2.2`. The reply, and all the next frames, go in unicast in VNI `10010`.

## 4. Between VLANs: H1 to H2

1. `H1` sends the packet to its gateway, `LEAF1`.
2. `LEAF1` finds `172.16.20.1/32` in VRF `SERVEURS`, with next hop `3.3.3.3`. This route comes from the type 2 route of `H2`.
3. `LEAF1` sends the packet in VNI `50001`.
4. `LEAF2` finds the VRF from the VNI, and routes the packet to VLAN 20.

Both leaves route the packet, with the same L3VNI in each direction: this is symmetric IRB.

## 5. Anycast gateway

Both leaves have the same gateway address and the same MAC address in each VLAN. A host always uses its local leaf, and keeps its gateway if it moves to the other one.

## 6. MTU

VXLAN adds 50 bytes to each packet. The fabric links use an MTU of 9216, so a full 1500-byte packet from a host crosses the fabric.
