// SPDX-License-Identifier: AGPL-3.0-only
pragma solidity >=0.8.0;

import {ERC20} from "../lib/solmate/src/tokens/ERC20.sol";

/// @notice Concrete wrapper around the abstract ERC20, used ONLY for testing.
/// @dev Exposes internal _mint/_burn so tests can set up state and verify them.
contract SolmateERC20 is ERC20 {
    constructor(string memory _name, string memory _symbol, uint8 _decimals) ERC20(_name, _symbol, _decimals) {}

    // Expose internal functions as external, test-only wrappers.
    function mint(address _to, uint256 _amount) external {
        _mint(_to, _amount);
    }

    function burn(address _from, uint256 _amount) external {
        _burn(_from, _amount);
    }
}
