{ pkgs, ... }:

{
    # The Loki host port is picked per checkout (tools/kind-ports), e.g.:
    # env.LOKI_ADDR="http://localhost:<make cluster-urls shows it>"
}
