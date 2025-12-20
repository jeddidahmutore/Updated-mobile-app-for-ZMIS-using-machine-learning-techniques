/// App Strings
/// Centralize all UI text for easy maintenance and future localization
class AppStrings {
  // ============ App Info ============
  static const String appName = 'ZMIS';
  static const String appFullName = 'Zambia Mining Intelligence System';
  static const String appTagline = 'Intelligent Mining Operations Management';

  // ============ Authentication ============
  static const String login = 'Login';
  static const String register = 'Register';
  static const String logout = 'Logout';
  static const String email = 'Email';
  static const String username = 'Username';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String forgotPassword = 'Forgot Password?';
  static const String role = 'Role';
  static const String selectRole = 'Select Role';
  static const String welcomeBack = 'Welcome Back!';
  static const String createAccount = 'Create Account';
  static const String alreadyHaveAccount = 'Already have an account?';
  static const String dontHaveAccount = "Don't have an account?";

  // ============ Validation Messages ============
  static const String emailRequired = 'Email is required';
  static const String invalidEmail = 'Invalid email format';
  static const String usernameRequired = 'Username is required';
  static const String passwordRequired = 'Password is required';
  static const String passwordTooShort = 'Password must be at least 8 characters';
  static const String passwordsDoNotMatch = 'Passwords do not match';
  static const String roleRequired = 'Role is required';
  static const String fieldRequired = 'This field is required';
  static const String invalidNumber = 'Please enter a valid number';
  static const String mustBePositive = 'Value must be greater than 0';

  // ============ Common Actions ============
  static const String save = 'Save';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String submit = 'Submit';
  static const String create = 'Create';
  static const String update = 'Update';
  static const String confirm = 'Confirm';
  static const String close = 'Close';
  static const String back = 'Back';
  static const String next = 'Next';
  static const String retry = 'Retry';
  static const String refresh = 'Refresh';
  static const String search = 'Search';
  static const String filter = 'Filter';
  static const String clearFilters = 'Clear Filters';
  static const String apply = 'Apply';

  // ============ Status Messages ============
  static const String loading = 'Loading...';
  static const String error = 'Error';
  static const String success = 'Success';
  static const String warning = 'Warning';
  static const String info = 'Info';
  static const String noData = 'No data available';
  static const String noResults = 'No results found';
  static const String tryAgain = 'Please try again';

  // ============ Dashboard ============
  static const String dashboard = 'Dashboard';
  static const String overview = 'Overview';
  static const String statistics = 'Statistics';
  static const String recentActivity = 'Recent Activity';
  static const String totalCompanies = 'Total Companies';
  static const String totalReports = 'Total Reports';
  static const String totalRevenue = 'Total Revenue';
  static const String pendingReports = 'Pending Reports';

  // ============ Companies ============
  static const String companies = 'Companies';
  static const String company = 'Company';
  static const String companyName = 'Company Name';
  static const String companyDetails = 'Company Details';
  static const String newCompany = 'New Company';
  static const String createCompany = 'Create Company';
  static const String editCompany = 'Edit Company';
  static const String registrationNumber = 'Registration Number';
  static const String contactEmail = 'Contact Email';
  static const String contactPhone = 'Contact Phone';
  static const String address = 'Address';
  static const String status = 'Status';
  static const String active = 'Active';
  static const String inactive = 'Inactive';

  // ============ Production Reports ============
  static const String reports = 'Reports';
  static const String report = 'Report';
  static const String productionReports = 'Production Reports';
  static const String reportDetails = 'Report Details';
  static const String newReport = 'New Report';
  static const String createReport = 'Create Report';
  static const String reportDate = 'Report Date';
  static const String mineralType = 'Mineral Type';
  static const String quantityProduced = 'Quantity Produced';
  static const String unit = 'Unit';
  static const String marketPrice = 'Market Price';
  static const String totalValue = 'Total Value';
  static const String royaltyDue = 'Royalty Due';
  static const String royaltyPaid = 'Royalty Paid';
  static const String pending = 'Pending';
  static const String approved = 'Approved';
  static const String rejected = 'Rejected';

  // ============ ML Predictions ============
  static const String predictions = 'Predictions';
  static const String revenuePrediction = 'Revenue Prediction';
  static const String fraudDetection = 'Fraud Detection';
  static const String predictRevenue = 'Predict Revenue';
  static const String detectFraud = 'Detect Fraud';
  static const String predictionPeriod = 'Prediction Period';
  static const String dailyRevenue = 'Daily Revenue';
  static const String confidence = 'Confidence';
  static const String riskLevel = 'Risk Level';
  static const String riskFactors = 'Risk Factors';
  static const String recommendations = 'Recommendations';
  static const String lowRisk = 'Low Risk';
  static const String mediumRisk = 'Medium Risk';
  static const String highRisk = 'High Risk';
  static const String criticalRisk = 'Critical Risk';

  // ============ Economic Forecasting ============
  static const String forecasting = 'Forecasting';
  static const String economicForecast = 'Economic Forecast';
  static const String miningRevenueForecast = 'Mining Revenue Forecast';
  static const String priceImpactAnalysis = 'Price Impact Analysis';
  static const String scenarioComparison = 'Scenario Comparison';
  static const String economicIndicators = 'Economic Indicators';
  static const String optimistic = 'Optimistic';
  static const String base = 'Base';
  static const String pessimistic = 'Pessimistic';

  // ============ Profile & Settings ============
  static const String profile = 'Profile';
  static const String myProfile = 'My Profile';
  static const String settings = 'Settings';
  static const String changePassword = 'Change Password';
  static const String currentPassword = 'Current Password';
  static const String newPassword = 'New Password';
  static const String theme = 'Theme';
  static const String lightMode = 'Light Mode';
  static const String darkMode = 'Dark Mode';
  static const String about = 'About';
  static const String version = 'Version';

  // ============ Minerals ============
  static const String copper = 'Copper';
  static const String cobalt = 'Cobalt';
  static const String gold = 'Gold';
  static const String emerald = 'Emerald';
  static const String manganese = 'Manganese';
  static const String limestone = 'Limestone';

  // ============ User Roles ============
  static const String admin = 'Administrator';
  static const String regulator = 'Regulator';
  static const String analyst = 'Analyst';
  static const String inspector = 'Inspector';

  // ============ Error Messages ============
  static const String somethingWentWrong = 'Something went wrong';
  static const String connectionError = 'Connection error. Please check your internet.';
  static const String serverError = 'Server error. Please try again later.';
  static const String unauthorizedError = 'Unauthorized. Please login again.';
  static const String notFoundError = 'Resource not found.';
  static const String validationError = 'Validation error. Please check your inputs.';

  // ============ Success Messages ============
  static const String loginSuccess = 'Login successful!';
  static const String registerSuccess = 'Registration successful!';
  static const String logoutSuccess = 'Logout successful!';
  static const String saveSuccess = 'Saved successfully!';
  static const String createSuccess = 'Created successfully!';
  static const String updateSuccess = 'Updated successfully!';
  static const String deleteSuccess = 'Deleted successfully!';
}
