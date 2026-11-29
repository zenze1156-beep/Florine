// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts@5.1.0/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts@5.1.0/access/Ownable.sol";

contract FlorineToken is ERC20, Ownable {
    address public minter;
    uint256 public constant MAX_SUPPLY = 5_000_000_000 ether;

    event MinterSet(address indexed minter);

    constructor() ERC20("Florine", "FLO") Ownable(msg.sender) {}

    modifier onlyMinter() {
        require(msg.sender == minter || msg.sender == owner(), "NOT_MINTER");
        _;
    }

    function setMinter(address m) external onlyOwner {
        require(m != address(0), "MINTER_ZERO");
        minter = m;
        emit MinterSet(m);
    }

    function mint(address to, uint256 amt) external onlyMinter {
        require(amt > 0, "AMOUNT_ZERO");
        require(totalSupply() + amt <= MAX_SUPPLY, "MAX_SUPPLY");
        _mint(to, amt);
    }
}