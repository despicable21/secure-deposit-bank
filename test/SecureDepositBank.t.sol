// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../contracts/Lab1Verifier.sol";
import "../contracts/SecureDepositBank.sol";

contract SecureDepositBankTest is Test {
    Lab1Verifier internal verifier;
    SecureDepositBank internal bank;

    address internal alice = address(0xA11CE);
    bytes internal secret = abi.encodePacked("my-random-secret-32bytes!!");
    bytes32 internal commitment;

    function setUp() public {
        verifier = new Lab1Verifier();
        bank = new SecureDepositBank(address(verifier));
        commitment = keccak256(abi.encodePacked(secret));

        vm.deal(alice, 10 ether);
        vm.startPrank(alice);
        bank.registration("Alice");
        bank.deposit{value: 1 ether}(commitment);
        vm.stopPrank();
    }

    function testWithdrawWithValidProof() public {
        vm.prank(alice);
        bank.withdrawal(0.5 ether, payable(alice), secret);
        (, uint256 bal,,) = bank.customers(alice);
        assertEq(bal, 0.5 ether);
    }

    function testWithdrawWithWrongProofReverts() public {
        bytes memory wrong = abi.encodePacked("wrong-secret");
        vm.prank(alice);
        vm.expectRevert(SecureDepositBank.ProofRejected.selector);
        bank.withdrawal(0.5 ether, payable(alice), wrong);
    }
}
