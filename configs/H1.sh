# H1 - Alpine Linux. In CML, these lines are in the boot configuration of the node.
sudo ip addr add 172.16.10.1/24 dev eth0
sudo ip route add default via 172.16.10.254
