# Network tuning

[Notebook](../../README.md) · [Performance](README.md) · [Build configuration](../Build%20and%20Packaging/README.md) · [Build log](../../Build%20Log/README.md)

I kept CUBIC with fq_codel in the September 16 revision. I would test an alternative on a link with known latency and loss, holding the endpoints and workload constant. The [network service settings](../Networking/Network%20Services.md) cover DNS and local discovery.

## TCP Congestion Control

### /etc/sysctl.d/40-network.conf

    #Select TCP CUBIC congestion control algorithm for LAN
	net.ipv4.tcp_congestion_control = cubic
	net.core.default_qdisc = fq_codel

	# Ubisoft fix from Universal Blue
     net.ipv4.tcp_mtu_probing = 1

	# Increase netdev receive queue
	# May help prevent losing packets
	net.core.netdev_max_backlog = 4096

[Link](https://www.reddit.com/r/linux_gaming/comments/10oc0dq/psa_for_people_having_trouble_connecting_to/)
[Link](https://blog.cloudflare.com/http-2-prioritization-with-nginx/)
[Link](https://github.com/CachyOS/CachyOS-Settings/blob/master/usr/lib/sysctl.d/70-cachyos-settings.conf)

### Alternative to evaluate

I considered BBR and BBRv3 for lossy or high-latency connections after reviewing CachyOS. I have yet to compare them with CUBIC on my workloads.

I used the following pair in the earlier BBR experiment.

    net.ipv4.tcp_congestion_control = bbr
    net.core.default_qdisc = fq

## DNS

### /etc/NetworkManager/conf.d/dns.conf

	[main]
	dns=systemd-resolved

CachyOS-Settings ships the same setting (`usr/lib/NetworkManager/conf.d/dns.conf`).
