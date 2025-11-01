function get_ssh_port() {
    local cluster=$1
    grep "ansible_ssh_port" "clusters/$cluster/hosts" | awk -F'=' '{print $2}' | tail -n1 || echo "22"
}