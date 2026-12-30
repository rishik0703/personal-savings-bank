// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Personal Savings Bank
/// @notice Anyone can deposit ETH. Only the deployer (owner) can withdraw it.
contract PersonalSavingsBank {
    // The wallet that deployed the contract
    address public owner;

    // Total wei each address has ever deposited (a record, not a withdrawable balance)
    mapping(address => uint) public totalDeposited;
    uint public depositCount;

    // True while a withdrawal is running
    bool private withdrawalInProgress;

    // Events are public logs of what happened
    event Deposited(address indexed from, uint amount);
    event Withdrawn(address indexed to, uint amount);

    // Reusable check: "_" is where the function body runs
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can do this");
        _;
    }

    // Blocks a second withdraw() while the first is still running
    modifier noReentrantWithdrawal() {
        require(!withdrawalInProgress, "Withdrawal already in progress");
        withdrawalInProgress = true;
        _;
        withdrawalInProgress = false;
    }

    // Runs only once, at deployment
    constructor() {
        owner = msg.sender;
    }

    // "payable" lets this function receive ETH
    function deposit() public payable {
        require(msg.value > 0, "Send some ETH");
        totalDeposited[msg.sender] += msg.value;
        depositCount += 1;
        emit Deposited(msg.sender, msg.value);
    }

    // Runs when someone sends plain ETH without calling a function
    receive() external payable {
        deposit();
    }

    // "view" means it only reads data. Result is in wei.
    function getBalance() public view returns (uint) {
        return address(this).balance;
    }

    // amount is in wei (1 ETH = 10^18 wei)
    function withdraw(uint amount) public onlyOwner noReentrantWithdrawal {
        require(amount > 0, "Amount must be greater than zero");
        require(amount <= address(this).balance, "Insufficient balance");

        emit Withdrawn(owner, amount);

        (bool success, ) = payable(owner).call{value: amount}("");
        require(success, "Transfer failed");
    }
}
