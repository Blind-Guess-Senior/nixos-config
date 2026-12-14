W=wlp0s20u2
nmcli dev set "$W" managed no
ip link set "$W" down
ip link set "$W" address 02:11:22:33:44:59
ip link set "$W" up
nmcli dev set "$W" managed yes

