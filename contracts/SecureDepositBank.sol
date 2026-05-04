// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @notice Интерфейс смарт-контракта 1-й лабораторной с функцией verifytx.
interface ILab1Verifier {
    function verifytx(bytes calldata preimage, bytes32 committedHash) external view returns (bool);
}

/// @title Лабораторная 2 — банк с депозитом по хешу секрета и выводом по доказательству
/// @dev Модификация логики депозита/вывода из учебного контракта `bank.sol` (регистрация + баланс).
contract SecureDepositBank {
    address public owner;

    struct Customer {
        string name;
        uint256 customerBalance;
        /// @dev Хеш случайного секрета (commitment), соответствующий адресу депозита.
        bytes32 commitmentHash;
        uint256 registrationTime;
    }

    ILab1Verifier public immutable lab1Verifier;

    mapping(address => Customer) public customers;

    error NotRegistered();
    error InsufficientBalance();
    error InvalidAmount();
    error CommitmentMismatch();
    error InvalidCommitment();
    error ProofRejected();

    constructor(address lab1Verifier_) {
        owner = msg.sender;
        lab1Verifier = ILab1Verifier(lab1Verifier_);
    }

    function registration(string memory _name) external {
        require(customers[msg.sender].registrationTime == 0, "Already registrated!");
        customers[msg.sender] = Customer(_name, 0, bytes32(0), block.timestamp);
    }

    /// @notice Депозит ETH + передача хеша секрета (не самого секрета).
    /// @param secretHash keccak256(abi.encodePacked(secret)) — клиент генерирует `secret` локально.
    function deposit(bytes32 secretHash) external payable {
        Customer storage c = customers[msg.sender];
        if (c.registrationTime == 0) revert NotRegistered();
        require(msg.value > 0, "Incorrect value!");
        if (secretHash == bytes32(0)) revert InvalidCommitment();

        if (c.commitmentHash == bytes32(0)) {
            c.commitmentHash = secretHash;
        } else if (c.commitmentHash != secretHash) {
            revert CommitmentMismatch();
        }

        c.customerBalance += msg.value;
    }

    /// @notice Вывод при успешной проверке прообраза через Lab1.verifytx.
    /// @param preimageProof байты секрета — доказательство знания прообраза сохранённого хеша.
    function withdrawal(uint256 _value, address payable _to, bytes calldata preimageProof) external {
        Customer storage c = customers[msg.sender];
        if (c.registrationTime == 0) revert NotRegistered();
        if (c.customerBalance < _value) revert InsufficientBalance();
        if (_value == 0) revert InvalidAmount();
        if (c.commitmentHash == bytes32(0)) revert InvalidCommitment();

        bool ok = lab1Verifier.verifytx(preimageProof, c.commitmentHash);
        if (!ok) revert ProofRejected();

        c.customerBalance -= _value;
        _to.transfer(_value);
    }

    function customerBalance() external view returns (uint256) {
        return customers[msg.sender].customerBalance;
    }

    function balanceSC() external view returns (uint256) {
        return address(this).balance;
    }
}
