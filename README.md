# RTN

A small mobile network that really works, built for fun: a Rust core and Dartvel apps.

RTN exists because [someone said a telco should just be rewritten in Rust](https://x.com/uthman_dev/status/2110243209444298778). So we did. RTN is an independent open-source project. It is not linked to any mobile network operator.

Its numbers (`0999 …`, `234999…`) and SIMs (MCC 999) are in ranges set aside for testing and
private networks. It uses no operator's name, logo or colours. RTN is teal and rust.

![MyRTN home screen](docs/screens/my-home-1280-light.png)

| | | |
|---|---|---|
| ![Home on a phone, dark](docs/screens/my-home-360-dark.png) | ![USSD dial pad on a phone](docs/screens/my-ussd-360-dark.png) | ![Operator console, live network](docs/screens/console-live-1280-light.png) |

More in [docs/screens](docs/screens/).

**Try it:** [rtn.sigmadev.digital](https://rtn.sigmadev.digital) runs the demo network. Sign in as any of
`0999 000 0001` to `0999 000 0050`. No real SMS is sent, so the demo shows the sign-in code on the page (only
for these test numbers). Everything on it is simulated.

## What is in it

| Part | Where | Written in |
|---|---|---|
| The network: subscriber registry, online charging with an idempotent ledger, USSD gateway, SMS centre, one-time sign-in codes, vouchers, loyalty, customer care, traffic simulator | [`core/`](core/) | Rust |
| A durable node: every change journalled before it is answered, replayed exactly on restart | `rtn_core::node` | Rust |
| HTTP API and the `rtn` CLI | `core/crates/rtn-api`, `core/crates/rtn-cli` | Rust |
| C ABI for in-process callers | `core/crates/rtn-ffi` | Rust |
| **MyRTN**, the self-service app, and the operator console | [`app/`](app/) | [Dartvel](https://dartvel.dev) 3.50.13 |

MyRTN does what a mobile operator's self-care app does. You can:

- sign in with your number and a code sent by SMS
- see your airtime, a data meter and every bundle
- buy data for yourself or for someone else
- recharge with a voucher or a card
- send airtime or share data
- borrow airtime
- collect and spend loyalty points
- see every transaction with a receipt
- read notifications and chat to customer care
- dial `*123#`
- manage your line, PIN and SIM

The operator console runs the network. It shows live traffic and money, and it manages
subscribers, the catalogue, vouchers, the care desk, the SMS centre and the ledger.

The plan and what milestones 1 and 2 became are in [docs/PLAN.md](docs/PLAN.md). Every route and
the core's RPC are in [docs/API.md](docs/API.md).

## Run it

You need Rust (stable), Flutter 3.47+ with Dart 3.13+, the Dartvel CLI
(`dart pub global activate dartvel_cli`) and Chrome or Chromium for the web build.

```sh
./demo.sh              # MyRTN with the core inside it, 50 subscribers, live traffic
./demo.sh --http       # the same, with the core as its own process (rtn serve)
./demo.sh --core-only  # just the core and its API
```

Then open **http://127.0.0.1:8740/**, sign in as any of `0999 000 0001` to `0999 000 0050`
(the demo shows the SMS code on the page, and transfers on lines 0001 to 0005 use PIN `1234`). Or go
to **/operator** with the console password that `demo.sh` prints. MockPay's card `4242 4242 4242 4242`
is approved and `4000 0000 0000 0002` is declined. No real money moves.

The network is saved in `.demo/network` and survives a restart. Delete `.demo/` to start fresh.

## How it fits together

```
 browser / Android ──► MyRTN (Dartvel: pages, backend functions, sessions)
                          │  in-process: librtn_ffi via dart:ffi ──► rtn-core + journal
                          └─ or HTTP: POST /v1/admin/rpc ──► rtn serve ──► rtn-core + journal
 rtn CLI, anything else ──► rtn-api (HTTP/JSON)
```

- The **core** is one `Network` value with no I/O, no clock and no random source of its own:
  callers pass the time and, where a code or PIN is made, a nonce. The same calls in the same
  order always give the same network, which is what lets the journal replay it exactly.
- **Charging** is online and idempotent: every operation carries a request id, a retry is never
  charged twice, and every balance change is a ledger entry. Property tests hold each account to
  the sum of its ledger and the network to conservation of money.
- **MyRTN** never holds the operator's token, and no page names a number it acts on: a backend
  function acts on the line of the Dartvel session that called it, behind a policy.

## Develop

```sh
cd core && cargo test --workspace && cargo clippy --workspace --all-targets -- -D warnings
cd core && cargo build --release            # the app's tests load librtn_ffi from here
cd app && flutter test && flutter analyze
cd app && dartvel build web-server          # one binary: build/server
```

## Licence

MIT. See [LICENSE](LICENSE).
