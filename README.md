# Personal Savings Bank

A Solidity smart contract built for Task 2 of the Kharagpur Blockchain Society Core Team Selection.

## What it does

| Function | Who can call it | What it does |
|---|---|---|
| `deposit()` | Anyone | Sends ETH into the contract |
| `getBalance()` | Anyone | Returns the contract's balance in wei |
| `withdraw(uint amount)` | Owner only | Sends `amount` wei to the owner |
| `totalDeposited(address)` | Anyone | Total wei that address has ever deposited (history, not a withdrawable balance) |
| `depositCount()` | Anyone | Number of deposits made |

The wallet that deploys the contract is the owner.

`totalDeposited` records past deposits only. It does not go down after a withdrawal and does not show what an address can withdraw. Use `getBalance()` for the ETH currently in the contract.

## Extras beyond the task
- Deposit history per address and a deposit counter
- Plain ETH transfers are recorded as deposits (`receive`)
- A reusable `onlyOwner` modifier
- Events for deposits and withdrawals
- A simple reentrancy guard on `withdraw`

## Safety checks
- A deposit must be greater than 0.
- Only the owner can withdraw.
- A withdrawal must be greater than 0.
- A withdrawal cannot exceed the balance (bonus requirement).
- `withdraw` has a reentrancy guard (`noReentrantWithdrawal`): it cannot be called again while a withdrawal is still running.
- If the ETH transfer fails, the whole withdrawal is undone.

## Run it in Remix
1. Open https://remix.ethereum.org and create `PersonalSavingsBank.sol`.
2. Compile with Solidity 0.8.20 or a compatible later 0.8.x version.
3. In "Deploy & Run", choose a Remix VM environment and click Deploy.
4. Set Value to 1 ether and call `deposit`.
5. Call `getBalance`: it shows `1000000000000000000` wei.
6. Call `withdraw` with `500000000000000000` (0.5 ETH).
7. Switch account and try `withdraw`: it fails with "Only owner can do this".

## Additional Test Cases
These are cases to try in Remix, with the expected result of each. Before each rejection test, make sure the selected account and Value match the case.

| Case | Steps | Expected result |
|---|---|---|
| Zero-value deposit | Set Value to 0 and call `deposit` | Fails: "Send some ETH" |
| Zero-value withdrawal | As owner, call `withdraw` with `0` | Fails: "Amount must be greater than zero" |
| Withdrawal above balance | As owner, call `withdraw` with more wei than `getBalance` shows | Fails: "Insufficient balance" |
| Non-owner withdrawal | Switch account and call `withdraw` with `1` | Fails: "Only owner can do this" |
| Direct ETH transfer | Set Value above 0, leave CALLDATA empty under "Low level interactions" and click "Transact" | `receive` records it: balance, `totalDeposited` and `depositCount` increase |

## Limitation
This is one owner's savings box, not a multi-user bank. Anyone who deposits cannot take the money back, because the task allows only the owner to withdraw. It is a learning project and has not been audited, so do not use it with real funds.
