# Validation

Captured on the running lab, on NX-OS 10.5(3). Outputs are shortened.

## 1. The spine sees both leaves

```text
SPINE1# show ip pim neighbor
Neighbor        Interface            Uptime    Expires   DR       Bidir-  BFD    ECMP Redirect
192.168.12.2    Ethernet1/1          03:34:49  00:01:41  1        yes     n/a     no
192.168.13.3    Ethernet1/2          03:34:38  00:01:41  1        yes     n/a     no

SPINE1# show bgp l2vpn evpn summary
Neighbor        V    AS    MsgRcvd    MsgSent   TblVer  InQ OutQ Up/Down  State/PfxRcd
2.2.2.2         4   123        277        271       51    0    0 03:52:57 4
3.3.3.3         4   123        275        267       51    0    0 03:52:41 4
```

Each leaf sends four type 2 routes: for each of its two hosts, one with the MAC address and one with the MAC and IP addresses.

## 2. Both leaves joined the multicast groups

```text
SPINE1# show ip mroute
(*, 239.1.1.10/32), uptime: 01:50:51, pim ip
  Incoming interface: loopback0, RPF nbr: 1.1.1.1
  Outgoing interface list: (count: 2)
    Ethernet1/2, uptime: 01:50:50, pim
    Ethernet1/1, uptime: 01:50:51, pim

(2.2.2.2/32, 239.1.1.10/32), uptime: 01:50:06, pim mrib ip
  Incoming interface: Ethernet1/1, RPF nbr: 192.168.12.2, internal
```

The second entry shows `LEAF1` as a source: it sends its BUM traffic of VLAN 10 to this group.

## 3. The three VNIs are up

```text
LEAF1# show nve vni
Interface VNI      Multicast-group   State Mode Type [BD/VRF]      Flags
--------- -------- ----------------- ----- ---- ------------------ -----
nve1      10010    239.1.1.10        Up    CP   L2 [10]
nve1      10020    239.1.1.20        Up    CP   L2 [20]
nve1      50001    n/a               Up    CP   L3 [SERVEURS]
```

## 4. The MAC addresses come from BGP

```text
LEAF2# show l2route evpn mac all
Topology    Mac Address    Prod   Flags              Seq No     Next-Hops
----------- -------------- ------ ------------------ ---------- ----------------------------
10          5254.00da.b48e BGP    SplRcv             0          2.2.2.2 (Label: 10010)
10          5254.00dc.81a6 Local  L,                 0          Eth1/2
20          5254.0063.6048 Local  L,                 0          Eth1/3
20          5254.009d.11e1 BGP    SplRcv             0          2.2.2.2 (Label: 10020)
```

## 5. One type 2 route serves both VNIs

The route of `H2`, received by `LEAF1`:

```text
LEAF1# show bgp l2vpn evpn 172.16.20.1
BGP routing table entry for [2]:[0]:[0]:[48]:[5254.0063.6048]:[32]:[172.16.20.1]/272, version 34
             Imported paths list: SERVEURS L3-50001 L2-10020
    3.3.3.3 (metric 20) from 1.1.1.1 (1.1.1.1)
      Received label 10020 50001
      Extcommunity: RT:123:10020 RT:123:50001 ENCAP:8 Router MAC:52f8.5231.1b08
```

It carries the L2VNI and the L3VNI, so `LEAF1` uses it for the VLAN and for the VRF:

```text
LEAF1# show ip route vrf SERVEURS
172.16.10.11/32, ubest/mbest: 1/0
    *via 3.3.3.3%default, [200/0], 01:41:25, bgp-123, internal, tag 123, segid: 50001 tunnelid: 0x3030303 encap: VXLAN
172.16.20.1/32, ubest/mbest: 1/0
    *via 3.3.3.3%default, [200/0], 01:46:02, bgp-123, internal, tag 123, segid: 50001 tunnelid: 0x3030303 encap: VXLAN
```

## 6. Symmetric IRB

```text
H1$ traceroute -n -m 5 -w 2 172.16.20.1
 1  172.16.10.254  1.697 ms  1.273 ms  1.161 ms
 2  172.16.10.254  6.092 ms  6.649 ms  5.917 ms
 3  172.16.20.1  10.481 ms  6.933 ms  7.265 ms
```

The packet is routed twice. Both hops show the same address, because it is the anycast gateway of `LEAF1`, then of `LEAF2`.

## 7. Ping tests

| Test | Path | Result |
|---|---|---|
| `H1` pings `HOST11` | Same VLAN, L2VNI `10010` | 5 of 5 |
| `HOST22` pings `H2` | Same VLAN, L2VNI `10020` | 5 of 5 |
| `H1` pings `H2` | Between VLANs, L3VNI `50001` | 5 of 5 |
| `HOST22` pings `HOST11` | Between VLANs, L3VNI `50001` | 5 of 5 |
| `H1` pings `HOST22` | Between VLANs, inside `LEAF1` | 5 of 5 |
| `H1` pings `HOST11` and `H2`, 1500-byte packets | Both VNI types | 5 of 5 each |
