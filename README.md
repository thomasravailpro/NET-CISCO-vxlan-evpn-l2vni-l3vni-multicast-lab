# Cisco VXLAN BGP EVPN Lab with L2VNI, L3VNI and Multicast for BUM Traffic

A fabric that **extends two VLANs between two leaves and routes between them**, on Cisco Nexus 9000v in Cisco Modeling Labs (CML).

Each protocol has one role: OSPF for the underlay, iBGP EVPN for the MAC and IP addresses of the hosts, and PIM for the broadcast traffic.

![Lab topology](docs/images/topology.svg)

## Features

- OSPF underlay, with a 9216-byte MTU on the fabric links
- iBGP EVPN overlay, with the spine as route reflector
- BUM traffic in multicast: PIM sparse mode, one group per L2VNI
- Two VLANs extended between the leaves with L2VNIs
- Routing between them with one L3VNI, in symmetric IRB
- Anycast gateway: same IP and MAC addresses on both leaves

## Documentation

| Page | Content |
|---|---|
| [Architecture](docs/architecture.md) | Role of each protocol, L2VNI and L3VNI, path of the packets |
| [IP plan](docs/ip-plan.md) | Addresses, VLANs, VNIs and multicast groups |
| [Build guide](docs/build-guide.md) | Step-by-step build, with checks |
| [Validation](docs/validation.md) | Outputs from the running lab |
| [Configurations](configs/) | The three switches and the four hosts |

Built on CML 2.10 with NX-OS 10.5(3). The [CML topology](topology/vxlan-evpn-l2vni-l3vni-lab.yaml) is included, the Cisco image is not. Each Nexus 9000v uses 12 GB of RAM. This is a learning lab: one spine, one rendezvous point, and no authentication.
