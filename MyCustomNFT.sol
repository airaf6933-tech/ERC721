
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";

contract MyCustomNFT is ERC721, Ownable, Pausable {

    mapping(address => bool) public frozen;

    string private _metadataURI;

    uint256 private _nextTokenId;
    uint256 public maxSupply;
    uint256 public mintedCount;

    constructor(
        string memory collectionName,
        string memory collectionSymbol,
        string memory metadataURI,
        uint256 startingTokenId,
        uint256 nftLimit
    )
        ERC721(collectionName, collectionSymbol)
        Ownable(msg.sender)
    {
        require(nftLimit > 0, "Invalid NFT limit");

        _metadataURI = metadataURI;
        _nextTokenId = startingTokenId;
        maxSupply = nftLimit;
    }

    function mint(address to)
        public
        onlyOwner
        returns (uint256)
    {
        require(mintedCount < maxSupply, "NFT limit reached");

        uint256 tokenId = _nextTokenId;

        _nextTokenId++;
        mintedCount++;

        _safeMint(to, tokenId);

        return tokenId;
    }

    function tokenURI(uint256 tokenId)
        public
        view
        override
        returns (string memory)
    {
        ownerOf(tokenId);
        return _metadataURI;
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
        address to,
        uint256 tokenId,
        address auth
    )
        internal
        override
        whenNotPaused
        returns (address)
    {
        address from = _ownerOf(tokenId);

        require(
            from == address(0) || !frozen[from],
            "Sender is frozen"
        );

        require(
            to == address(0) || !frozen[to],
            "Recipient is frozen"
        );

        return super._update(to, tokenId, auth);
    }
}
