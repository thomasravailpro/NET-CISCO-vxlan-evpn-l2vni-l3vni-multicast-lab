# Build guide

The complete files are in [`configs/`](../configs/). All values are in the [IP plan](ip-plan.md).

## 1. OSPF underlay

On the three switches, on `loopback0` and on each fabric link. On `LEAF1`:

```text
feature ospf
!
route-map ANNOUNCE-LO0 permit 10
  match interface loopback0
!
router ospf 1
  router-id 2.2.2.2
  redistribute direct route-map ANNOUNCE-LO0
!
interface loopback0
  ip address 2.2.2.2/32
!
interface Ethernet1/1
  no switchport
  mtu 9216
  ip address 192.168.12.2/24
  ip router ospf 1 area 0.0.0.0
  no shutdown
```

**Check:** `show ip ospf neighbors` on `SPINE1` shows two neighbors in `FULL`, and the loopbacks ping each other.

## 2. Multicast

The same lines on the three switches. On `SPINE1`, also add `Ethernet1/2`.

```text
feature pim
!
ip pim rp-address 1.1.1.1 group-list 239.1.1.0/24
!
interface loopback0
  ip pim sparse-mode
!
interface Ethernet1/1
  ip pim sparse-mode
```

**Check:** `show ip pim neighbor` on `SPINE1` shows both leaves.

## 3. EVPN overlay

On `SPINE1`, with the same lines for `LEAF2` (`3.3.3.3`):

```text
nv overlay evpn
feature bgp
feature nv overlay
!
router bgp 123
  router-id 1.1.1.1
  neighbor 2.2.2.2
    remote-as 123
    update-source loopback0
    address-family l2vpn evpn
      send-community extended
      route-reflector-client
```

On each leaf, with its own `router-id`:

```text
nv overlay evpn
feature bgp
feature nv overlay
!
router bgp 123
  router-id 2.2.2.2
  neighbor 1.1.1.1
    remote-as 123
    update-source loopback0
    address-family l2vpn evpn
      send-community extended
```

**Check:** `show bgp l2vpn evpn summary` on `SPINE1` shows a number in the `State/PfxRcd` column for both leaves.

## 4. L2VNIs

The same lines on both leaves, then put the host ports in their VLAN. The example is `LEAF1`.

```text
feature vn-segment-vlan-based
!
vlan 10
  vn-segment 10010
vlan 20
  vn-segment 10020
!
interface nve1
  no shutdown
  host-reachability protocol bgp
  source-interface loopback0
  member vni 10010
    mcast-group 239.1.1.10
  member vni 10020
    mcast-group 239.1.1.20
!
interface Ethernet1/2
  switchport access vlan 10
!
interface Ethernet1/3
  switchport access vlan 20
```

**Check:** `H1` pings `HOST11`, and `H2` pings `HOST22`. The VLANs do not reach each other yet.

## 5. L3VNI

On both leaves. On `LEAF2`, use `rd 2:2`.

```text
feature interface-vlan
!
vlan 1020
  vn-segment 50001
!
vrf context SERVEURS
  vni 50001
  rd 1:1
  address-family ipv4 unicast
    route-target both auto
    route-target both auto evpn
!
interface Vlan1020
  no shutdown
  vrf member SERVEURS
  ip forward
!
interface nve1
  member vni 50001 associate-vrf
```

**Check:** `show nve vni` shows the three VNIs in `Up`, with `L3 [SERVEURS]` for `50001`.

## 6. Anycast gateway

The same lines on both leaves:

```text
fabric forwarding anycast-gateway-mac 0000.2222.3333
!
interface Vlan10
  no shutdown
  vrf member SERVEURS
  ip address 172.16.10.254/24
  fabric forwarding mode anycast-gateway
!
interface Vlan20
  no shutdown
  vrf member SERVEURS
  ip address 172.16.20.254/24
  fabric forwarding mode anycast-gateway
```

Enter `vrf member` before the address, because it removes the address already configured.

**Check:** `show ip route vrf SERVEURS` shows a `/32` route for each remote host, with `encap: VXLAN`.

## 7. Hosts and test

On `H1`. The other hosts have their own file in [`configs/`](../configs/).

```text
sudo ip addr add 172.16.10.1/24 dev eth0
sudo ip route add default via 172.16.10.254
```

**Check:** `H1` pings the three other hosts.

Save with `copy running-config startup-config` on the three switches.
