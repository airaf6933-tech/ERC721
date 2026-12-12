
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";

contract MyCustomToken is ERC20, Ownable, Pausable {

    mapping(address => bool) public frozen;

    uint8 private _customDecimals;

    constructor(
        string memory tokenName,
        string memory tokenSymbol,
        uint256 initialSupply,
        uint8 decimalUnits
    )
        ERC20(tokenName, tokenSymbol)
        Ownable(msg.sender)
    {
        require(decimalUnits <= 18, "Maximum 18 decimals");

        _customDecimals = decimalUnits;

        _mint(
            msg.sender,
            initialSupply * (10 ** uint256(decimalUnits))
        );
    }

    function decimals() public view override returns (uint8) {
        return _customDecimals;
    }

    function pause() public onlyOwner {
        _pause();
    }

    function unpause() public onlyOwner {
        _unpause();
    }

    function freeze(address account) public onlyOwner {
        require(account != address(0), "Invalid address");
        require(!frozen[account], "Already frozen");

        frozen[account] = true;
    }

    function unfreeze(address account) public onlyOwner {
        require(frozen[account], "Not frozen");

        frozen[account] = false;
    }

    function _update(
        address from,
        address to,
        uint256 value
    ) internal override whenNotPaused {

        if (from != address(0)) {
            require(!frozen[from], "Sender is frozen");
        }

        if (to != address(0)) {
            require(!frozen[to], "Recipient is frozen");
        }

        super._update(from, to, value);
    }
}
