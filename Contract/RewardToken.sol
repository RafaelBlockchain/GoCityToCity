// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract RewardToken is ERC20, Ownable {
    uint256 public constant INITIAL_SUPPLY = 210_000_000 * 10 ** 18;

    constructor() ERC20("RewardToken", "RWT") Ownable(msg.sender) {
        _mint(msg.sender, INITIAL_SUPPLY);
    }

    /**
     * @dev Mint new tokens, only accessible by the contract owner.
     * @param to Address to which the new tokens will be sent.
     * @param amount Number of tokens to mint (in wei units).
     */
    function mint(address to, uint256 amount) public onlyOwner {
        _mint(to, amount);
    }

    /**
     * @dev Burn tokens from the sender's balance.
     * @param amount Number of tokens to burn (in wei units).
     */
    function burn(uint256 amount) public {
        _burn(msg.sender, amount);
    }
}
