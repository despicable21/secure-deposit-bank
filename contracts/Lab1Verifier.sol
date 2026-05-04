// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Лабораторная 1 — верификатор (интерфейс для лаб. 2)
/// @notice Доказательство знания прообраза: клиент при выводе передаёт `preimage`;
///         контракт сверяет keccak256(abi.encodePacked(preimage)) с сохранённым хешем.
contract Lab1Verifier {
    /// @notice Имя функции совпадает с формулировкой задания (verifytx).
    /// @param preimage байты секрета (прообраз), который клиент держит при себе до вывода
    /// @param committedHash значение, зафиксированное при депозите (commitment)
    function verifytx(bytes calldata preimage, bytes32 committedHash) external pure returns (bool) {
        return keccak256(abi.encodePacked(preimage)) == committedHash;
    }
}
