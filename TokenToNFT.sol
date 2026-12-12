
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/IERC20Metadata.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

interface IMyCustomNFT {
    function mint(address to) external returns (uint256);
}

contract TokenToNFT is ReentrancyGuard {
    using SafeERC20 for IERC20;

    IERC20 public immutable paymentToken;
    IMyCustomNFT public immutable nft;

    uint256 public immutable tokensPerNFT;
    uint256 public immutable price;
    uint8 public immutable tokenDecimals;

    event NFTPurchased(
        address indexed buyer,
        uint256 indexed tokenId,
        uint256 amountPaid
    );

    constructor(
        address tokenAddress,
        address nftAddress,
        uint256 tokenAmount
    ) {
        require(tokenAddress != address(0), "Invalid token");
        require(nftAddress != address(0), "Invalid NFT");
        require(tokenAmount > 0, "Invalid token amount");

        paymentToken = IERC20(tokenAddress);
        nft = IMyCustomNFT(nftAddress);

        uint8 decimalsValue = IERC20Metadata(tokenAddress).decimals();

        require(decimalsValue <= 18, "Unsupported decimals");

        tokenDecimals = decimalsValue;
        tokensPerNFT = tokenAmount;
        price = tokenAmount * (10 ** uint256(decimalsValue));
    }

    function buyNFT() public nonReentrant {
        require(
            paymentToken.allowance(msg.sender, address(this)) >= price,
            "Approve enough tokens"
        );

        paymentToken.safeTransferFrom(
            msg.sender,
            address(this),
            price
        );

        uint256 tokenId = nft.mint(msg.sender);

        emit NFTPurchased(msg.sender, tokenId, price);
    }
}
