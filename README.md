# evm3d

A 3D dungeon crawler that runs inside the EVM. Every frame is one `eth_call`: the client sends the player state and a key press, and the contract returns the next state and the rendered frame. It's a raycaster with textured brick walls, distance fog and a flagstone floor.

![evm3d](demo.gif)

## Play

Needs Go 1.23+ and a terminal with Unicode half blocks (macOS or Linux).

```bash
go install github.com/VanshSahay/evm3d/cmd/evm3d@latest
evm3d
```

WASD to move, arrows to look, q to quit.

It defaults to PublicNode's mainnet RPC, which can be slow. A local node is much smoother:

```bash
anvil --gas-limit 100000000 --code-size-limit 100000
evm3d -rpc http://127.0.0.1:8545
```

Flags: `-rpc`, `-n` (frames per call), `-fps`, `-snap out.png`, `-gif out.gif`.

## How it works

`frames(x, z, yaw, pitch, key, n, w, h)` in `src/Dungeon.sol` applies the key for `n` ticks and returns the final state plus `n` frames of `w` x `2h` pixels, one byte each (material and brightness). The client turns those into colors and prints two pixels per cell with `▀`.

A remote RPC costs a round trip per call, so the client asks for 8 frames at a time and fetches the next batch while playing the current one. That's why input lags a little on a remote node.

## Develop

```bash
forge install foundry-rs/forge-std
forge test
forge inspect Dungeon deployedBytecode > cmd/evm3d/dungeon.hex
EVM3D_RPC=http://127.0.0.1:8545 go test ./...
```
