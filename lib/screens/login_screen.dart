import 'dart:io'; // 👈 For exit(0)
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'main_menu.dart';
import '../global_data.dart';
import 'setup_screen.dart';
import '../config_manager.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override

  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  
  // Controllers
  final _companyCodeController = TextEditingController();
  final _companyPasswordController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _userIdController = TextEditingController();
  final _userNameController = TextEditingController();
  final _passwordController = TextEditingController();

  // Focus nodes
  final FocusNode _companyCodeFocus = FocusNode();
  final FocusNode _companyPasswordFocus = FocusNode();
  final FocusNode _userIdFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  // State
  bool isLoading = false;
  String error = '';
  bool _obscurePassword = true;
  bool _obscureCompanyPassword = true;
  bool rememberCompany = true;
  bool _companyValid = false;
  bool _userValid = false;

  List<String> _databaseList = [];
  String? _selectedDatabase;
  String _retrievedCompanyPassword = '';
  String _retrievedPassword = '';
  String _validFrom = '';
  String _validTo = '';

  final ScrollController _scrollController = ScrollController();

  
  // 🔹 Load both server URLs
  Future<void> _loadBaseUrls() async {
    final url1 = await ConfigManager.getBaseUrl();
    final url2 = await ConfigManager.getBaseUrl2(); 
    setState(() {
      GlobalData.SystechServer = url1;
      GlobalData.CustomerServer = url2;
    });
  }

 

  @override
  void initState() {
    _loadBaseUrls();
    super.initState();

   

    _loadCompanyCredentials();

    _companyCodeFocus.addListener(() {
      if (!_companyCodeFocus.hasFocus) _checkCompanyCode();
    });

    _companyPasswordFocus.addListener(() {
      if (!_companyPasswordFocus.hasFocus) _verifyCompanyPassword();
    });

    _userIdFocus.addListener(() {
      if (!_userIdFocus.hasFocus) _checkUserId();
    });

    // 👇 Removed the password focus redirect listener (this caused timing issue)
  
   }

  @override
  void dispose() {
    _companyCodeController.dispose();
    _companyPasswordController.dispose();
    _companyNameController.dispose();
    _userIdController.dispose();
    _userNameController.dispose();
    _passwordController.dispose();
    _companyCodeFocus.dispose();
    _companyPasswordFocus.dispose();
    _userIdFocus.dispose();
    _passwordFocus.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Load saved company credentials
  Future<void> _loadCompanyCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString('companyCode');
    final savedPassword = prefs.getString('companyPassword');

    if (savedCode != null) _companyCodeController.text = savedCode;
    if (savedPassword != null) _companyPasswordController.text = savedPassword;

    if (savedCode != null && savedPassword != null) {
      await _checkCompanyCode();
      await _verifyCompanyPassword();
    }
  }

  // Save company credentials
  Future<void> _saveCompanyCredentials(String code, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('companyCode', code);
    await prefs.setString('companyPassword', password);
  }

  // STEP 1: Check company code
  Future<void> _checkCompanyCode() async {
    final code = _companyCodeController.text.trim();
    if (code.isEmpty) return;

    setState(() {
      isLoading = true;
      error = '';
      _companyNameController.text = '';
      _databaseList = [];
      _selectedDatabase = null;
      _companyValid = false;
    });

    final result = await ApiService.checkCompanyCode(code);
    setState(() => isLoading = false);

    if (result == null || result['valid'] == false) {
      setState(() => error = 'Invalid company code.');
      return;
    }

    setState(() {
      _companyNameController.text = result['companyName'] ?? '';
      _retrievedCompanyPassword = result['companyPassword'] ?? '';
      _validFrom = result['validfrom'] ?? '';
      _validTo = result['validto'] ?? '';
      _databaseList = List<String>.from(result['databasenameList'] ?? []);
      if (_databaseList.isNotEmpty) _selectedDatabase = _databaseList.first;
    });
  }

  // STEP 2: Verify company password + validity
  Future<void> _verifyCompanyPassword() async {
    final enteredPass = _companyPasswordController.text.trim();
    if (enteredPass.isEmpty) return;

    if (enteredPass != _retrievedCompanyPassword) {
      setState(() {
        error = 'Invalid company password.';
        _companyValid = false;
      });
      return;
    }

    if (!_isWithinValidDateRange(_validFrom, _validTo)) {
      setState(() {
        error =
            'Company login period expired.\nValid from $_validFrom to $_validTo.';
        _companyValid = false;
      });
      return;
    }

    setState(() {
      error = '';
      _companyValid = true;
    });

    if (rememberCompany) {
      await _saveCompanyCredentials(
          _companyCodeController.text, _companyPasswordController.text);
    }

    Future.delayed(const Duration(milliseconds: 300), () {
      if (_databaseList.length == 1) {
        FocusScope.of(context).requestFocus(_userIdFocus);
      } else if (_databaseList.length > 1) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent / 3,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please select a database before login'),
          duration: Duration(seconds: 2),
        ));
      }
    });
  }

  bool _isWithinValidDateRange(String from, String to) {
    try {
      final fmt = DateFormat('dd/MM/yyyy');
      final now = DateTime.now();
      final start = fmt.parse(from);
      final end = fmt.parse(to);
      return now.isAfter(start.subtract(const Duration(days: 1))) &&
          now.isBefore(end.add(const Duration(days: 1)));
    } catch (_) {
      return false;
    }
  }

 // STEP 3: Check user ID
Future<void> _checkUserId() async {
  if (!_companyValid || _selectedDatabase == null) {
    setState(() => _userValid = false);
    FocusScope.of(context).requestFocus(_userIdFocus); // 👈 Stay in user ID
    return;
  }

  final userid = _userIdController.text.trim();
  if (userid.isEmpty) {
    setState(() {
      _userValid = false;
      _passwordController.clear();
    });
   // FocusScope.of(context).requestFocus(_userIdFocus); // 👈 Stay in user ID
    return;
  }

  setState(() {
    isLoading = true;
    error = '';
    _userNameController.text = '';
  });

  final result = await ApiService.checkUserId(
    userid,
    _selectedDatabase!,
    _companyCodeController.text.trim(),
  );

  setState(() => isLoading = false);

  if (result == null) {
    setState(() {
      error = 'Error connecting to server.';
      _userValid = false;
      _passwordController.clear();
    });
    FocusScope.of(context).requestFocus(_userIdFocus); // 👈 Stay in user ID
    return;
  }

  if (result['valid'] == false) {
    setState(() {
      error = 'Invalid User ID.';
      _userValid = false;
      _passwordController.clear();
    });
    FocusScope.of(context).requestFocus(_userIdFocus); // 👈 Stay in user ID
    return;
  }

  // ✅ Success
  setState(() {
    _userNameController.text = result['userName'] ?? '';
    _retrievedPassword = result['password'] ?? '';
    GlobalData.EmailYN = result['emailYN'] ?? '';
    GlobalData.PdfYN = result['pdfYN'] ?? '';
    GlobalData.ExcelYN = result['excelYN'] ?? '';
    GlobalData.ReportYN = result['reportYN'] ?? '';

    _userValid = true;
  });

  // ✅ Move to password field only when valid
  Future.delayed(const Duration(milliseconds: 200), () {
    if (mounted) FocusScope.of(context).requestFocus(_passwordFocus);
  });
}


 // get company info from branch code "hq"
  Future<void> _getCompanyinfo() async {
    final code = "HQ";
    if (code.isEmpty) return;

    setState(() {
      isLoading = true;
      error = '';
    
    });

    final result = await ApiService.checkBranchCode(GlobalData.DatabaseName,code);
   if (!mounted) return; // 🚨 Important check

	setState(() => isLoading = false);

	if (result == null || result['valid'] == false) {
 	 if (!mounted) return;
  	setState(() => error = 'Invalid branch code.');
 	 return;
	}

	if (!mounted) return;
	setState(() {
 	 GlobalData.CompanyName = result['branchName'] ?? '';
	});


  }



  // STEP 4: Final login check
  Future<void> _login() async {
    final enteredPass = _passwordController.text.trim();

    if (_userIdController.text.isEmpty || enteredPass.isEmpty) {
      setState(() => error = 'Please enter both User ID and Password.');
      return;
    }

    if (!_companyValid) {
      setState(() => error = 'Company verification required.');
      return;
    }

    if (!_userValid) {
      setState(() => error = 'Valid User ID required.');
      return;
    }

    if (enteredPass != _retrievedPassword) {
      setState(() => error = 'Incorrect password.');
      return;
    }

    GlobalData.CompanyCode = _companyCodeController.text;
    GlobalData.CompanyName = _companyNameController.text;
    GlobalData.DatabaseName = _selectedDatabase ?? '';
    GlobalData.UserId = _userIdController.text;


    await _getCompanyinfo();
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainMenu()),
    );
  }

  // Exit App
  void _exitApp() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Exit Program"),
        content: const Text("Are you sure you want to close the app?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              exit(0);
            },
            child: const Text(
              "Exit",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
appBar: AppBar(
  title: const Text('Systech MMS System (V1)'),
  actions: [
    IconButton(
      icon: const Icon(Icons.settings),
      tooltip: 'Configuration Setup',
      onPressed: () {
        FocusManager.instance.primaryFocus?.unfocus();
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SetupScreen()),
        );
      },
    ),
  ],
),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Company Code
            TextField(
              controller: _companyCodeController,
              focusNode: _companyCodeFocus,
              decoration: const InputDecoration(
                labelText: 'Company Code',
                prefixIcon: Icon(Icons.apartment),
              ),
            ),
            const SizedBox(height: 8),

            // Company Name
            TextField(
              controller: _companyNameController,
              enabled: false,
              decoration: const InputDecoration(
                labelText: 'Company Name',
                prefixIcon: Icon(Icons.business),
              ),
            ),
            const SizedBox(height: 8),

            // Company Password
            TextField(
              controller: _companyPasswordController,
              focusNode: _companyPasswordFocus,
              obscureText: _obscureCompanyPassword,
              decoration: InputDecoration(
                labelText: 'Company Password',
                prefixIcon: const Icon(Icons.key),
                suffixIcon: IconButton(
                  icon: Icon(_obscureCompanyPassword
                      ? Icons.visibility_off
                      : Icons.visibility),
                  onPressed: () => setState(
                      () => _obscureCompanyPassword = !_obscureCompanyPassword),
                ),
              ),
            ),
            const SizedBox(height: 8),

            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Remember Company Credentials'),
              value: rememberCompany,
              onChanged: (value) =>
                  setState(() => rememberCompany = value ?? true),
            ),
            const SizedBox(height: 8),

            // Database selection
            _databaseList.isEmpty
                ? TextField(
                    enabled: false,
                    decoration: const InputDecoration(
                      labelText: 'Database (not loaded)',
                      prefixIcon: Icon(Icons.storage),
                    ),
                  )
                : (_databaseList.length == 1
                    ? TextField(
                        enabled: false,
                        controller:
                            TextEditingController(text: _databaseList.first),
                        decoration: const InputDecoration(
                          labelText: 'Database',
                          prefixIcon: Icon(Icons.storage),
                        ),
                      )
                    : DropdownButtonFormField<String>(
                        value: _selectedDatabase,
                        decoration: const InputDecoration(
                          labelText: 'Select Database',
                          prefixIcon: Icon(Icons.storage),
                        ),
                        items: _databaseList
                            .map((db) => DropdownMenuItem(
                                  value: db,
                                  child: Text(db),
                                ))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _selectedDatabase = v),
                      )),
            const SizedBox(height: 8),

            // User ID
            TextField(
              controller: _userIdController,
              focusNode: _userIdFocus,
              decoration: const InputDecoration(
                labelText: 'User ID',
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 8),

            // User Name
            TextField(
              controller: _userNameController,
              enabled: false,
              decoration: const InputDecoration(
                labelText: 'User Name',
                prefixIcon: Icon(Icons.badge),
              ),
            ),
            const SizedBox(height: 8),

            // Password
            TextField(
              controller: _passwordController,
              focusNode: _passwordFocus,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword
                      ? Icons.visibility_off
                      : Icons.visibility),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
            ),
            const SizedBox(height: 20),

            if (isLoading) const CircularProgressIndicator(),

            if (!isLoading)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [


                  ElevatedButton(
                    onPressed: _exitApp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Exit Program',
                      style: TextStyle(fontSize: 16, color: Colors.red),
                    ),
                  ),

                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Login',
                      style: TextStyle(fontSize: 16, color: Colors.blue),
                    ),
                  ),
                ],
              ),

            if (error.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                error,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
