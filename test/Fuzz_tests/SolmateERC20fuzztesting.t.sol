// SPDX-License-Identifier: MIT
pragma solidity >=0.8.0;

import {Test} from "forge-std/Test.sol";
import {SolmateERC20} from "../../src/SolmateERC20.sol";

/// @dev quick note the exercise asked try to reach the unchecked code block but
///       it can't be reached it will revert this way or the other with revert the panic 0x11 error
///       which is overflow or underflow, so that is what it is but i also added some working paths also.
contract solmateErc20fuzzTest is Test {
    SolmateERC20 token;
    address alice;
    address bob;
    address wal;

    function setUp() public {
        token = new SolmateERC20("meow", "mw", 18);
        alice = makeAddr("alice");
        bob = makeAddr("bob");
        wal = makeAddr("wal");
    }

    function testfuzz_testIftransferOverflows(uint256 _mintAmount) public {
        _mintAmount = bound(_mintAmount, 0, type(uint256).max - 1);
        token.mint(bob, _mintAmount);

        vm.startPrank(bob);
        vm.expectRevert();
        token.transfer(alice, _mintAmount + 1);
        vm.stopPrank();
    }

    function testfuzz_testIftransferFromOverflows(
        uint256 _mintAmount,
        uint256 _allowanceAmount,
        uint256 _aliceSpending,
        bool _approval,
        bool _isMaxAllowance
    ) public {
        _mintAmount = bound(_mintAmount, 0, type(uint256).max - 1);
        _allowanceAmount = bound(_allowanceAmount, 1, type(uint256).max - 1);
        _aliceSpending = bound(_aliceSpending, 0, _allowanceAmount);
        token.mint(bob, _mintAmount);

        if (_approval) {
            if (_isMaxAllowance) {
                vm.prank(bob);
                bool ok = token.approve(alice, type(uint256).max);
                assertTrue(ok, "approval failes");

                uint256 allowanceBefore = token.allowance(bob, alice);

                vm.prank(alice);
                token.transferFrom(bob, wal, _mintAmount);

                uint256 allowanceLeftAfter = token.allowance(bob, alice);

                assertEq(allowanceBefore, allowanceLeftAfter);
            } else {
                if (_aliceSpending <= _mintAmount && _aliceSpending <= _allowanceAmount) {
                    vm.prank(bob);
                    bool ok = token.approve(alice, _allowanceAmount);
                    assertTrue(ok, "approval failes");

                    uint256 allowanceBefore = token.allowance(bob, alice);

                    vm.prank(alice);
                    token.transferFrom(bob, wal, _aliceSpending);

                    uint256 allowanceLeftAfter = token.allowance(bob, alice);

                    assertEq(allowanceLeftAfter, allowanceBefore - _aliceSpending);
                }
            }
        } else {
            vm.startPrank(alice);
            vm.expectRevert();
            token.transferFrom(bob, wal, _mintAmount + 1);
            vm.stopPrank();
        }
    }

    function testfuzz_testIfmintOverflows(uint256 _mintAmount) public {
        _mintAmount = bound(_mintAmount, 0, type(uint256).max - 1);
        token.mint(bob, 1);

        if (_mintAmount == type(uint256).max - 1) {
            vm.expectRevert();
            token.mint(bob, _mintAmount + 1);
        } else {
            token.mint(bob, _mintAmount + 1);
        }
    }

    function testfuzz_testIfburnUnderflow(uint256 _burnAmount, uint256 _mintAmount, bool _isMinted) public {
        _burnAmount = bound(_burnAmount, 1, type(uint256).max - 1);
        _mintAmount = bound(_mintAmount, 0, type(uint256).max - 10_000e18);

        if (_isMinted) {
            token.mint(bob, _mintAmount);
            if (_burnAmount > _mintAmount) {
                vm.expectRevert();
                token.burn(bob, _burnAmount);
            } else {
                token.burn(bob, _burnAmount);
            }
        } else {
            vm.expectRevert();
            token.burn(bob, _burnAmount);
        }
    }
}
