//! Utility functions for GST certificate processing
//!
//! This module contains helper functions for generating cryptographic commitments
//! and error handling for GST certificate verification.

use alloy_primitives::keccak256;
use std::error::Error;
use std::fmt;

use crate::SalaryDocument;

/// Generate a commitment hash from the salary document data
pub fn generate_commitment(salary: &SalaryDocument) -> [u8; 32] {
    let mut combined_input = Vec::new();
    combined_input.extend_from_slice(&salary.signature.message_digest);
    combined_input.extend_from_slice(salary.salary_range.as_bytes());
    combined_input.extend_from_slice(&salary.signature.public_key);

    keccak256(&combined_input).as_slice().try_into().unwrap()
}

#[derive(Debug)]
pub enum SalaryVerificationError {
    PdfVerificationFailed(String),
    RegexCompilationFailed(String),
    BasicSalaryNotFound,
}

impl fmt::Display for SalaryVerificationError {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        match self {
            SalaryVerificationError::PdfVerificationFailed(msg) => {
                write!(f, "PDF verification failed: {}", msg)
            }
            SalaryVerificationError::RegexCompilationFailed(msg) => {
                write!(f, "Regex compilation failed: {}", msg)
            }
            SalaryVerificationError::BasicSalaryNotFound => {
                write!(f, "Total salary not found in PDF")
            }
        }
    }
}

impl Error for SalaryVerificationError {}
