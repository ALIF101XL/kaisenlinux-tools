KAISEN LINUX :

curl -fsSL https://deb.kaisenlinux.org/kaisen.gpg | sudo gpg --dearmor -o /etc/apt/trusted.gpg.d/kaisen.gpg

echo "deb https://deb.kaisenlinux.org kaisen-rolling main contrib non-free non-free-firmware" | sudo tee /etc/apt/sources.list.d/kaisen.list && sudo apt update

