############################################################
# SSH wrapper with custom options
function ssh {
    local mode=""
    local pf_ports=""
    local proxy_port=""

    local -a ssh_args
    ssh_args=()

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -pf|--port-forward)
                mode="port-forward"
                pf_ports="$2"
                shift 2
                ;;
            -px|--proxy)
                mode="proxy"
                proxy_port="$2"
                shift 2
                ;;
	     --proxy=*)
	         mode="proxy"
	         proxy_port="${1#*=}"
	         shift
	         ;;
	     --port-forward=*)
	         mode="port-forward"
	         pf_ports="${1#*=}"
	         shift
	         ;;
            *)
                ssh_args+=("$1")
                shift
                ;;
        esac
    done

    case "$mode" in
        port-forward)
            if [[ -z "$pf_ports" ]]; then
                echo "Usage: ssh [-pf|--port-forward] local_port:remote_port host [ssh options]"
                return 1
            fi

            local local_port="${pf_ports%%:*}"
            local remote_port="${pf_ports##*:}"

            if [[ -z "$local_port" || -z "$remote_port" ]]; then
                echo "Invalid port format. Use local_port:remote_port"
                return 1
            fi

            echo "####################################"
            echo "### OPEN http://127.0.0.1:${local_port}"
            echo "####################################"

            command ssh \
                -N \
                -L "${local_port}:127.0.0.1:${remote_port}" \
                "${ssh_args[@]}"
            ;;

        proxy)
            if [[ -z "$proxy_port" || "$proxy_port" != <-> ]]; then
                echo "Invalid proxy port"
                return 1
            fi

            command ssh \
                -N \
                -D "${proxy_port}" \
                "${ssh_args[@]}"
            ;;

        *)
            command ssh "${ssh_args[@]}"
            ;;
    esac
}

