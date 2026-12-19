// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Ilist';

  @override
  String get onboardingTitle1 => 'You need this every day';

  @override
  String get onboardingSubtitle1 => 'Make your shopping smart';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingTitle2 => 'Why use this app?';

  @override
  String get onboardingSubtitle2 =>
      'Add your daily expense amount and start buying.';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get listsTitle => 'Lists';

  @override
  String get listsSubtitle => 'Lists & shopping';

  @override
  String get searchListsHint => 'Search lists';

  @override
  String get sortLists => 'Sort lists';

  @override
  String get filterLists => 'Filter lists';

  @override
  String get filterCurrency => 'Currency';

  @override
  String get filterBuyType => 'Buy type';

  @override
  String get filterAmount => 'Amount';

  @override
  String get filterAll => 'All';

  @override
  String get filterBiggestAmount => 'Biggest amount';

  @override
  String get filterSmallestAmount => 'Smallest amount';

  @override
  String get filterClear => 'Clear filters';

  @override
  String get listCurrencyLabel => 'Currency';

  @override
  String get sortNewest => 'Newest first';

  @override
  String get sortOldest => 'Oldest first';

  @override
  String get sortNameAz => 'Name A–Z';

  @override
  String get sortNameZa => 'Name Z–A';

  @override
  String get sortHighestTotal => 'Highest total';

  @override
  String get sortLowestTotal => 'Lowest total';

  @override
  String get emptyListsTitle => 'No shopping lists yet';

  @override
  String get emptyListsBody =>
      'Create your first shopping list to start tracking your purchases.';

  @override
  String get emptyFilteredLists => 'No lists match this filter.';

  @override
  String get addList => 'Add list';

  @override
  String get createListTitle => 'New list';

  @override
  String get editListTitle => 'Edit list';

  @override
  String get listNameLabel => 'List name';

  @override
  String get listDetailsLabel => 'Details (optional)';

  @override
  String get listDateLabel => 'Date';

  @override
  String get save => 'Save';

  @override
  String get add => 'Add';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get addItem => 'Add item';

  @override
  String get createItemTitle => 'Add your items!';

  @override
  String get editItemTitle => 'Edit item';

  @override
  String get itemNameLabel => 'Name';

  @override
  String get itemPriceLabel => 'Price';

  @override
  String get itemQuantityLabel => 'Quantity';

  @override
  String get itemImageLabel => 'Image';

  @override
  String get pickFromGallery => 'Gallery';

  @override
  String get pickFromCamera => 'Camera';

  @override
  String get removeImage => 'Remove image';

  @override
  String get addImage => 'Add image';

  @override
  String get changeImage => 'Change image';

  @override
  String get emptyItemsTitle => 'This list is empty';

  @override
  String get emptyItemsBody => 'Tap add to add a label or note.';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String get deleteListTitle => 'Delete list?';

  @override
  String get deleteListBody =>
      'This list and all of its items will be removed. This cannot be undone.';

  @override
  String get deleteItemTitle => 'Delete item?';

  @override
  String get deleteItemBody => 'This item will be removed from the list.';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get priceRequired => 'Enter a valid price';

  @override
  String get priceNegative => 'Price cannot be negative';

  @override
  String get quantityRequired => 'Enter a valid quantity';

  @override
  String get quantityTooSmall => 'Quantity must be greater than zero';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get imagePermissionError =>
      'Photo permission was denied. You can enable it in Settings.';

  @override
  String get imageSaveError => 'Could not save the image.';

  @override
  String get missingImage => 'Image not found';

  @override
  String get retry => 'Retry';

  @override
  String get currencySymbol => 'AFN';

  @override
  String get walletTitle => 'Wallet';

  @override
  String get themeLight => 'Light mode';

  @override
  String get themeDark => 'Dark mode';

  @override
  String get walletOpen => 'Open wallet';

  @override
  String get walletBalance => 'Balance';

  @override
  String get walletShowBalance => 'Show balance';

  @override
  String get walletHideBalance => 'Hide balance';

  @override
  String get walletIncome => 'Income';

  @override
  String get walletExpense => 'Expense';

  @override
  String get walletAll => 'All';

  @override
  String get walletAdd => 'Add transaction';

  @override
  String get walletAddIncome => 'Add income';

  @override
  String get walletAddExpense => 'Add expense';

  @override
  String get walletEditIncome => 'Edit income';

  @override
  String get walletEditExpense => 'Edit expense';

  @override
  String get walletHistory => 'History';

  @override
  String get walletAmountLabel => 'Amount';

  @override
  String get walletTitleLabel => 'Title';

  @override
  String get walletNoteLabel => 'Note (optional)';

  @override
  String get walletDateLabel => 'Date';

  @override
  String get dateYearLabel => 'Year';

  @override
  String get dateMonthLabel => 'Month';

  @override
  String get dateDayLabel => 'Day';

  @override
  String get walletEmptyTitle => 'No transactions yet';

  @override
  String get walletEmptyBody =>
      'Add income or an expense to start tracking your wallet.';

  @override
  String get walletEmptyFiltered => 'No transactions match this filter.';

  @override
  String get walletAmountRequired => 'Enter a valid amount';

  @override
  String get walletAmountTooSmall => 'Amount must be greater than zero';

  @override
  String get walletTitleRequired => 'Title is required';

  @override
  String get walletShoppingExpense => 'Shopping';

  @override
  String get walletDeleteTitle => 'Delete transaction?';

  @override
  String get walletDeleteBody =>
      'This transaction will be removed from your wallet.';

  @override
  String get walletChooseType => 'What do you want to add?';

  @override
  String get walletAddCurrency => 'Add currency';

  @override
  String get walletChooseCurrency => 'Which currency do you want to add?';

  @override
  String get walletCurrencyUsd => 'US Dollar';

  @override
  String get walletCurrencyIrr => 'Iranian Rial';

  @override
  String get walletCurrencyAfn => 'Afghani';

  @override
  String get walletCurrencyEur => 'Euro';

  @override
  String get walletCurrencyPkr => 'Pakistani Rupee';

  @override
  String get walletNewCurrency => 'New currency';

  @override
  String get walletCurrencyCodeLabel => 'Currency code';

  @override
  String get walletCurrencyNameLabel => 'Currency name';

  @override
  String get walletCurrencySymbolLabel => 'Symbol';

  @override
  String get walletCurrencyCodeInvalid => 'Enter a 3-letter currency code';

  @override
  String get walletCurrencyNameRequired => 'Currency name is required';

  @override
  String get walletCurrencySymbolRequired => 'Currency symbol is required';

  @override
  String get walletCurrencyExists => 'This currency is already added';

  @override
  String get shopOnline => 'Shop online';

  @override
  String get ifinaxTitle => 'iFinaX';

  @override
  String get icatalogTitle => 'iCatalog';

  @override
  String get ifinaxInfo => 'About iFinaX';

  @override
  String get ifinaxInfoBody =>
      'iFinaX is store, inventory, and sales software. iCatalog is the online storefront for nearby shops so you can browse items and order. iList writes the daily shopping list and connects to the catalog.';

  @override
  String get ifinaxWebsite => 'iFinaX website';

  @override
  String get icatalogWebsite => 'iCatalog website';

  @override
  String get ifinaxPlayStore => 'Google Play';

  @override
  String get ifinaxAppStore => 'App Store';

  @override
  String get openLinkError => 'Could not open the link.';
}
