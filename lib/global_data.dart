import 'package:flutter/material.dart';
import 'dart:typed_data'; // 👈 must be first

class GlobalData {
  static String CompanyCode = '';
  static String CompanyName = '';
  static String CompanyAdd1 = '';
  static String CompanyAdd2 = '';
  static String CompanyAdd3 = '';
  static String CompanyPostcode = '';
  static String CompanyCity = '';
  static String CompanyState = '';
  static String CompanyCountry = '';
  static String CompanyTelno = '';
  static String CompanyMobileno = '';
  static String CompanyEmail = '';
  static String CompanyWebsite = '';

  static String DatabaseName = '';
  static String UserId = '';
 // 👇 Add these two new permission fields
  static String EmailYN = '';
  static String PdfYN = '';
  static String ExcelYN = '';
  static String ReportYN = '';
  // 👇 Add this shared email controller
  static final TextEditingController emailController =
      TextEditingController(text: 'systechcsb@yahoo.com');

 static String SystechServer = '';
 static String CustomerServer = '';

 static String branchCode = '';
 static String branchName = '';
 static String branchAdd1 = '';
 static String branchAdd2 = '';
 static String branchAdd3 = '';
 static String branchCity = '';
 static String branchState = '';
 static String branchPostcode = '';
 static String branchCountry = '';
 static String branchTelno = '';
 static String branchFaxno = '';
 static String branchHpno = '';
 static String branchContactperson = '';
 static String branchEmail = '';
 static String branchWebsite = '';
 static String branchCompregno = '';

 static String branchAddress = '';
 static String branchTelfax = '';
 static String branchEmailwebsite = '';
 static String branchGstno = '';
 static String branchSstno = '';
 static Uint8List? branchlogoBytes; // 🖼️ Add this

}
