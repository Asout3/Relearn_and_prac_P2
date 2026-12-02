// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";
import {AMM} from "../../src/AMM.sol";

contract SqrtHarness is AMM(address(0x123), address(0x456)) {
    function sqrtExternal(uint256 y) external pure returns (uint256) {
        return sqrt(y);
    }
}

contract SqrtDiffTest is Test {
    SqrtHarness internal harness;

    function setUp() public {
        harness = new SqrtHarness();
    }

    function test_FFI_Echo() public {
        string[] memory inputs = new string[](3);
        inputs[0] = "echo";
        inputs[1] = "-n";
        inputs[2] = "meow meow";

        assertEq(vm.ffiString(inputs), "meow meow");
    }

    function testFuzz_Sqrt_MatchesPython(uint256 y) public {
        string[] memory inputs = new string[](3);
        inputs[0] = "python3";
        inputs[1] = "script/sqrt_ref.py";
        inputs[2] = vm.toString(y);

        uint256 expected = vm.ffiUint(inputs);

        uint256 actual = harness.sqrtExternal(y);

        assertEq(actual, expected, "sqrt mismatch");
    }

    function test_Sqrt_BoundaryTable() public {
        uint256 n = 2 ** 64;

        uint256[14] memory ys =
            [uint256(0), 1, 2, 3, 4, 8, 9, 15, 16, 17, n * n - 1, n * n, n * n + 1, type(uint256).max];

        for (uint256 i; i < ys.length; i++) {
            uint256 y = ys[i];

            string[] memory inputs = new string[](3);
            inputs[0] = "python3";
            inputs[1] = "script/sqrt_ref.py";
            inputs[2] = vm.toString(y);

            uint256 expected = vm.ffiUint(inputs);
            uint256 actual = harness.sqrtExternal(y);

            assertEq(actual, expected, "diff mismatch on boundary y");
        }

        assertEq(harness.sqrtExternal(type(uint256).max), 2 ** 128 - 1);
    }
}
