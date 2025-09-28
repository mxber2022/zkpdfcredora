//! Salary Document Verification Library
//!
//! This library provides functions for verifying salary documents and extracting
//! key information from PDF documents. It handles PDF parsing, signature verification,
//! and data extraction with proper error handling.

use alloy_sol_types::sol;

use zkpdf_lib::{verify_and_extract, PdfSignatureResult};

use crate::utils::SalaryVerificationError;

pub mod utils;

pub struct SalaryDocument {
    pub salary_range: String,  // e.g., "2500-3500", "3000-4000"
    pub signature: PdfSignatureResult,
}

sol! {
    /// The public values encoded as a struct that can be easily deserialized inside Solidity.
    struct PublicValuesStruct {
        string salary_range;    // Range instead of exact amount
        bool signature_valid;
        bytes32 document_commitment;
        bytes32 public_key_hash;
    }
}

/// Salary Document verification function that extracts basic salary information
pub fn verify_salary_document(pdf_bytes: Vec<u8>) -> Result<SalaryDocument, SalaryVerificationError> {
    let verified_content = verify_and_extract(pdf_bytes)
        .map_err(|e| SalaryVerificationError::PdfVerificationFailed(e.to_string()))?;

    let full_text = verified_content.pages.join(" ");

    // Try multiple patterns to find salary information
    let patterns = vec![
        (r"Net Pay:\s*\$(\d+(?:,\d{3})*(?:\.\d{2})?)", "Net Pay"),
        (r"Basic Salary\s+\d+\s+hours\s+\$(\d+(?:,\d{3})*(?:\.\d{2})?)", "Basic Salary Amount"),
        (r"Total\s*:?\s*\$(\d+(?:,\d{3})*(?:\.\d{2})?)", "Total"),
        (r"Basic Salary\s*:?\s*\$(\d+(?:,\d{3})*(?:\.\d{2})?)", "Basic Salary"),
        (r"Salary\s*:?\s*\$(\d+(?:,\d{3})*(?:\.\d{2})?)", "Salary"),
        (r"Amount\s*:?\s*\$(\d+(?:,\d{3})*(?:\.\d{2})?)", "Amount"),
    ];
    
    let mut basic_salary = None;
    for (pattern, _name) in patterns {
        if let Ok(regex) = regex::Regex::new(pattern) {
            if let Some(captures) = regex.captures(&full_text) {
                if let Some(matched) = captures.get(1) {
                    basic_salary = Some(matched.as_str().to_string());
                    break;
                }
            }
        }
    }
    
    let basic_salary = basic_salary.ok_or(SalaryVerificationError::BasicSalaryNotFound)?;
    
    // Convert exact amount to salary range for privacy
    let salary_range = convert_to_range(&basic_salary);

    Ok(SalaryDocument {
        salary_range,
        signature: verified_content.signature,
    })
}

/// Convert exact salary amount to a privacy-preserving range
fn convert_to_range(salary_str: &str) -> String {
    // Parse the salary amount
    let salary: f64 = salary_str.replace(",", "").parse().unwrap_or(0.0);
    
    // Define salary ranges (you can customize these)
    let ranges = vec![
        (0.0, 1000.0, "0-1000"),
        (1000.0, 2000.0, "1000-2000"),
        (2000.0, 3000.0, "2000-3000"),
        (3000.0, 4000.0, "3000-4000"),
        (4000.0, 5000.0, "4000-5000"),
        (5000.0, 6000.0, "5000-6000"),
        (6000.0, 7000.0, "6000-7000"),
        (7000.0, 8000.0, "7000-8000"),
        (8000.0, 9000.0, "8000-9000"),
        (9000.0, 10000.0, "9000-10000"),
        (10000.0, f64::INFINITY, "10000+"),
    ];
    
    // Find the appropriate range
    for (min, max, range_str) in ranges {
        if salary >= min && salary < max {
            return range_str.to_string();
        }
    }
    
    // Default fallback
    "unknown".to_string()
}
