
 // SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// Change these import paths if your actual filenames differ.
import "./MyCustomToken.sol";
import "./MyCustomNFT.sol";
import "./TokenToNFT.sol";

contract Factory {

    struct TokenConfig {
        string name;
        string symbol;
        uint256 initialSupply;
        uint8 decimalUnits;
    }

    struct NFTConfig {
        string name;
        string symbol;
        string metadataURI;
        uint256 startingTokenId;
        uint256 nftLimit;
    }

    struct Project {
        address creator;

        address tokenAddress;
        address nftAddress;
        address tokenToNFTAddress;

        string tokenName;
        string tokenSymbol;
        uint256 initialSupply;
        uint8 decimals;

        string nftName;
        string nftSymbol;
        string metadataURI;
        uint256 startingTokenId;
        uint256 nftLimit;

        uint256 tokensPerNFT;
    }

    Project[] private projects;

    event ProjectCreated(
        address indexed creator,
        address tokenAddress,
        address nftAddress,
        address tokenToNFTAddress,
        uint256 projectId
    );

    function createProject(
        TokenConfig calldata tokenConfig,
        NFTConfig calldata nftConfig,
        uint256 tokensPerNFT
    ) public returns (uint256) {

        require(tokensPerNFT > 0, "Invalid token price");

        // Deploy custom token
        MyCustomToken token = new MyCustomToken(
            tokenConfig.name,
            tokenConfig.symbol,
            tokenConfig.initialSupply,
            tokenConfig.decimalUnits
        );

        // Send initial supply to creator
        token.transfer(msg.sender, token.totalSupply());

        // Transfer token ownership to creator
        token.transferOwnership(msg.sender);

        // Deploy custom NFT
        MyCustomNFT nft = new MyCustomNFT(
            nftConfig.name,
            nftConfig.symbol,
            nftConfig.metadataURI,
            nftConfig.startingTokenId,
            nftConfig.nftLimit
        );

        // Deploy purchase contract
        TokenToNFT purchase = new TokenToNFT(
            address(token),
            address(nft),
            tokensPerNFT
        );

        // Give purchase contract minting permission
        nft.transferOwnership(address(purchase));

        // Store project
        uint256 projectId = projects.length;

        projects.push();

        Project storage p = projects[projectId];

        p.creator = msg.sender;

        p.tokenAddress = address(token);
        p.nftAddress = address(nft);
        p.tokenToNFTAddress = address(purchase);

        p.tokenName = tokenConfig.name;
        p.tokenSymbol = tokenConfig.symbol;
        p.initialSupply = tokenConfig.initialSupply;
        p.decimals = tokenConfig.decimalUnits;

        p.nftName = nftConfig.name;
        p.nftSymbol = nftConfig.symbol;
        p.metadataURI = nftConfig.metadataURI;
        p.startingTokenId = nftConfig.startingTokenId;
        p.nftLimit = nftConfig.nftLimit;

        p.tokensPerNFT = tokensPerNFT;

        emit ProjectCreated(
            msg.sender,
            address(token),
            address(nft),
            address(purchase),
            projectId
        );

        return projectId;
    }

    // Total projects created
    function getProjectCount()
        public
        view
        returns (uint256)
    {
        return projects.length;
    }

    // Get project contract addresses
    function getProjectAddresses(uint256 projectId)
        public
        view
        returns (
            address tokenAddress,
            address nftAddress,
            address purchaseAddress
        )
    {
        require(projectId < projects.length, "Invalid project");

        Project storage p = projects[projectId];

        return (
            p.tokenAddress,
            p.nftAddress,
            p.tokenToNFTAddress
        );
    }

    // Get project creator
    function getProjectCreator(uint256 projectId)
        public
        view
        returns (address)
    {
        require(projectId < projects.length, "Invalid project");

        return projects[projectId].creator;
    }

    // Get token customization
    function getTokenConfig(uint256 projectId)
        public
        view
        returns (
            string memory name,
            string memory symbol,
            uint256 supply,
            uint8 decimalUnits
        )
    {
        require(projectId < projects.length, "Invalid project");

        Project storage p = projects[projectId];

        return (
            p.tokenName,
            p.tokenSymbol,
            p.initialSupply,
            p.decimals
        );
    }

    // Get NFT customization
    function getNFTConfig(uint256 projectId)
        public
        view
        returns (
            string memory name,
            string memory symbol,
            string memory uri,
            uint256 startingId,
            uint256 limit
        )
    {
        require(projectId < projects.length, "Invalid project");

        Project storage p = projects[projectId];

        return (
            p.nftName,
            p.nftSymbol,
            p.metadataURI,
            p.startingTokenId,
            p.nftLimit
        );
    }

    // Get payment configuration
    function getPaymentConfig(uint256 projectId)
        public
        view
        returns (uint256)
    {
        require(projectId < projects.length, "Invalid project");

        return projects[projectId].tokensPerNFT;
    }
}
