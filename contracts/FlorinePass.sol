// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts@5.1.0/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts@5.1.0/access/Ownable.sol";
import "@openzeppelin/contracts@5.1.0/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts@5.1.0/utils/Strings.sol";

interface IFlorineToken {
    function mint(address to, uint256 amt) external;
}

contract FlorinePass is ERC721, Ownable, ReentrancyGuard {
    using Strings for uint256;

    IFlorineToken public immutable token;
    uint256 public constant REWARD = 12_200 ether;
    uint256 public constant MAX_SUPPLY = 250_000;
    uint256 public constant WINDOW = 30 days;

    uint256 public nextId = 1;
    uint64 public claimStart;
    uint64 public claimEnd;

    mapping(address => bool) public claimed;
    string private _base;

    event Claimed(address indexed user, uint256 indexed id, uint256 reward);

    constructor(address _token) ERC721("Florine Pass", "FLOPASS") Ownable(msg.sender) {
        require(_token != address(0), "TOKEN_ZERO");
        token = IFlorineToken(_token);
        claimStart = uint64(block.timestamp);
        claimEnd = uint64(block.timestamp + WINDOW);
    }

    function setWindow(uint64 s, uint64 e) external onlyOwner {
        require(s < e, "BAD_WINDOW");
        claimStart = s;
        claimEnd = e;
    }

    function setBaseURI(string calldata b) external onlyOwner { _base = b; }

    function _baseURI() internal view override returns (string memory) { return _base; }

    function claim() external nonReentrant returns (uint256 id) {
        require(block.timestamp >= claimStart && block.timestamp <= claimEnd, "WINDOW_CLOSED");
        require(!claimed[msg.sender], "ALREADY_CLAIMED");
        require(nextId <= MAX_SUPPLY, "SOLD_OUT");

        claimed[msg.sender] = true;
        id = nextId++;

        token.mint(msg.sender, REWARD);
        _mint(msg.sender, id);

        emit Claimed(msg.sender, id, REWARD);
    }

    function tokenURI(uint256 id) public view override returns (string memory) {
        _requireOwned(id);
        return string(abi.encodePacked(_base, id.toString(), ".json"));
    }
}