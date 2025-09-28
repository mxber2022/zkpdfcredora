// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ISP1Verifier} from "@sp1-contracts/ISP1Verifier.sol";

struct PublicValuesStruct {
    string salary_range;    // Range instead of exact amount
    bool signature_valid;
    bytes32 document_commitment;
    bytes32 public_key_hash;
}

/// @title SalaryVerifier.
/// @author Succinct Labs
/// @notice This contract implements salary document verification using SP1 zkVM proofs.
contract SalaryVerifier {
    /// @notice The address of the SP1 verifier contract.
    /// @dev This can either be a specific SP1Verifier for a specific version, or the
    ///      SP1VerifierGateway which can be used to verify proofs for any version of SP1.
    ///      For the list of supported verifiers on each chain, see:
    ///      https://github.com/succinctlabs/sp1-contracts/tree/main/contracts/deployments
    address public verifier;

    /// @notice The verification key for the salary verification program.
    bytes32 public salaryProgramVKey;

    /// @notice Mapping to store verified salary documents
    mapping(bytes32 => bool) public verifiedDocuments;

    /// @notice Mapping to store verified public key hashes
    mapping(bytes32 => bool) public verifiedPublicKeys;

    /// @notice Event emitted when a salary document is verified
    event SalaryDocumentVerified(
        string indexed salary_range,
        bytes32 document_commitment,
        bytes32 public_key_hash
    );

    constructor(address _verifier, bytes32 _salaryProgramVKey) {
        verifier = _verifier;
        salaryProgramVKey = _salaryProgramVKey;
    }

    /// @notice The entrypoint for verifying the proof of a salary document.
    /// @param _publicValues The encoded public values.
    /// @param _proofBytes The encoded proof.
    function verifySalaryProof(bytes calldata _publicValues, bytes calldata _proofBytes)
        public
        view
        returns (string memory, bool, bytes32, bytes32)
    {
        ISP1Verifier(verifier).verifyProof(salaryProgramVKey, _publicValues, _proofBytes);
        PublicValuesStruct memory publicValues = abi.decode(_publicValues, (PublicValuesStruct));
        return (
            publicValues.salary_range,
            publicValues.signature_valid,
            publicValues.document_commitment,
            publicValues.public_key_hash
        );
    }

    /// @notice Verify salary document and store the verification result
    /// @param _publicValues The encoded public values.
    /// @param _proofBytes The encoded proof.
    function verifyAndStoreSalary(bytes calldata _publicValues, bytes calldata _proofBytes)
        external
        returns (string memory, bool, bytes32, bytes32)
    {
        ISP1Verifier(verifier).verifyProof(salaryProgramVKey, _publicValues, _proofBytes);
        PublicValuesStruct memory publicValues = abi.decode(_publicValues, (PublicValuesStruct));
        
        // Store verification results
        verifiedDocuments[publicValues.document_commitment] = true;
        verifiedPublicKeys[publicValues.public_key_hash] = true;

        // Emit event
        emit SalaryDocumentVerified(
            publicValues.salary_range,
            publicValues.document_commitment,
            publicValues.public_key_hash
        );

        return (
            publicValues.salary_range,
            publicValues.signature_valid,
            publicValues.document_commitment,
            publicValues.public_key_hash
        );
    }

    /// @notice Check if a document commitment has been verified
    /// @param _documentCommitment The document commitment to check
    function isDocumentVerified(bytes32 _documentCommitment) external view returns (bool) {
        return verifiedDocuments[_documentCommitment];
    }

    /// @notice Check if a public key hash has been verified
    /// @param _publicKeyHash The public key hash to check
    function isPublicKeyVerified(bytes32 _publicKeyHash) external view returns (bool) {
        return verifiedPublicKeys[_publicKeyHash];
    }
}
