// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name =
        (locale.countryCode?.isEmpty ?? false)
            ? locale.languageCode
            : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `EN`
  String get currentLanguage {
    return Intl.message('EN', name: 'currentLanguage', desc: '', args: []);
  }

  /// `English`
  String get country {
    return Intl.message('English', name: 'country', desc: '', args: []);
  }

  /// `Language`
  String get language {
    return Intl.message('Language', name: 'language', desc: '', args: []);
  }

  /// `Chuyển sang Tiếng Việt`
  String get changeLanguage {
    return Intl.message(
      'Chuyển sang Tiếng Việt',
      name: 'changeLanguage',
      desc: '',
      args: [],
    );
  }

  /// `Sёttїngs`
  String get settings {
    return Intl.message('Sёttїngs', name: 'settings', desc: '', args: []);
  }

  /// `Ёё Її Ӓӓ Ӧӧ Ӱӱ Ṳṳ`
  String get specialCharactor {
    return Intl.message(
      'Ёё Її Ӓӓ Ӧӧ Ӱӱ Ṳṳ',
      name: 'specialCharactor',
      desc: '',
      args: [],
    );
  }

  /// `HH:mm dd/MM`
  String get formatShortDateTime {
    return Intl.message(
      'HH:mm dd/MM',
      name: 'formatShortDateTime',
      desc: '',
      args: [],
    );
  }

  /// `dd/MM/yyyy`
  String get formatDate {
    return Intl.message('dd/MM/yyyy', name: 'formatDate', desc: '', args: []);
  }

  /// `dd/MM/yy`
  String get formatShortDate {
    return Intl.message(
      'dd/MM/yy',
      name: 'formatShortDate',
      desc: '',
      args: [],
    );
  }

  /// `TRAIN TICKET - VIETNAM RAILWAY`
  String get veTauDSVN {
    return Intl.message(
      'TRAIN TICKET - VIETNAM RAILWAY',
      name: 'veTauDSVN',
      desc: '',
      args: [],
    );
  }

  /// `TRAIN TICKET`
  String get veTau {
    return Intl.message('TRAIN TICKET', name: 'veTau', desc: '', args: []);
  }

  /// ` - VÉ TÀU ĐIỆN TỬ MUA TẠI ĐÂY`
  String get veTau0 {
    return Intl.message(
      ' - VÉ TÀU ĐIỆN TỬ MUA TẠI ĐÂY',
      name: 'veTau0',
      desc: '',
      args: [],
    );
  }

  /// `PAYMENT VIA VISA/MASTER CARD`
  String get veTau1 {
    return Intl.message(
      'PAYMENT VIA VISA/MASTER CARD',
      name: 'veTau1',
      desc: '',
      args: [],
    );
  }

  /// `PAYMENT VIA SCAN QR`
  String get veTau2 {
    return Intl.message(
      'PAYMENT VIA SCAN QR',
      name: 'veTau2',
      desc: '',
      args: [],
    );
  }

  /// `PAYMENT AND GET TICKETS HERE`
  String get veTau3 {
    return Intl.message(
      'PAYMENT AND GET TICKETS HERE',
      name: 'veTau3',
      desc: '',
      args: [],
    );
  }

  /// `~ no more ~`
  String get noMore {
    return Intl.message('~ no more ~', name: 'noMore', desc: '', args: []);
  }

  /// `Continue`
  String get next {
    return Intl.message('Continue', name: 'next', desc: '', args: []);
  }

  /// `Back`
  String get back {
    return Intl.message('Back', name: 'back', desc: '', args: []);
  }

  /// `Confirm`
  String get confirm {
    return Intl.message('Confirm', name: 'confirm', desc: '', args: []);
  }

  /// `Close`
  String get close {
    return Intl.message('Close', name: 'close', desc: '', args: []);
  }

  /// `Exit to the home page`
  String get exit {
    return Intl.message(
      'Exit to the home page',
      name: 'exit',
      desc: '',
      args: [],
    );
  }

  /// `Share`
  String get share {
    return Intl.message('Share', name: 'share', desc: '', args: []);
  }

  /// `Hotline (+84) 0913006469`
  String get hotline {
    return Intl.message(
      'Hotline (+84) 0913006469',
      name: 'hotline',
      desc: '',
      args: [],
    );
  }

  /// `Self order kiosk to buy electronic train tickets and pay via card or bank account`
  String get kioskWelcome {
    return Intl.message(
      'Self order kiosk to buy electronic train tickets and pay via card or bank account',
      name: 'kioskWelcome',
      desc: '',
      args: [],
    );
  }

  /// `to`
  String get di {
    return Intl.message('to', name: 'di', desc: '', args: []);
  }

  /// `From {gaDi}`
  String di2(Object gaDi) {
    return Intl.message('From $gaDi', name: 'di2', desc: '', args: [gaDi]);
  }

  /// `return`
  String get ve {
    return Intl.message('return', name: 've', desc: '', args: []);
  }

  /// `Station`
  String get ga {
    return Intl.message('Station', name: 'ga', desc: '', args: []);
  }

  /// `From`
  String get gaDi {
    return Intl.message('From', name: 'gaDi', desc: '', args: []);
  }

  /// `Select departure station`
  String get selectGaDi {
    return Intl.message(
      'Select departure station',
      name: 'selectGaDi',
      desc: '',
      args: [],
    );
  }

  /// `To`
  String get gaDen {
    return Intl.message('To', name: 'gaDen', desc: '', args: []);
  }

  /// `Select destination`
  String get selectGaDen {
    return Intl.message(
      'Select destination',
      name: 'selectGaDen',
      desc: '',
      args: [],
    );
  }

  /// `Departure`
  String get ngayDi {
    return Intl.message('Departure', name: 'ngayDi', desc: '', args: []);
  }

  /// `Departure`
  String get gioDi {
    return Intl.message('Departure', name: 'gioDi', desc: '', args: []);
  }

  /// `Departure date`
  String get selectNgayDi {
    return Intl.message(
      'Departure date',
      name: 'selectNgayDi',
      desc: '',
      args: [],
    );
  }

  /// `DepartureDate/ReturnDate incorrect`
  String get ngayDiNgayVeIncorrect {
    return Intl.message(
      'DepartureDate/ReturnDate incorrect',
      name: 'ngayDiNgayVeIncorrect',
      desc: '',
      args: [],
    );
  }

  /// `Return`
  String get ngayVe {
    return Intl.message('Return', name: 'ngayVe', desc: '', args: []);
  }

  /// `Arrival`
  String get gioDen {
    return Intl.message('Arrival', name: 'gioDen', desc: '', args: []);
  }

  /// `Select return date`
  String get selectNgayVe {
    return Intl.message(
      'Select return date',
      name: 'selectNgayVe',
      desc: '',
      args: [],
    );
  }

  /// `Choose a round-trip ticket`
  String get chonVeChieuVeKhuHoi {
    return Intl.message(
      'Choose a round-trip ticket',
      name: 'chonVeChieuVeKhuHoi',
      desc: '',
      args: [],
    );
  }

  /// `Round-trip`
  String get khuHoi {
    return Intl.message('Round-trip', name: 'khuHoi', desc: '', args: []);
  }

  /// `Find trains`
  String get timChuyenTau {
    return Intl.message(
      'Find trains',
      name: 'timChuyenTau',
      desc: '',
      args: [],
    );
  }

  /// `Select Station`
  String get searchGa {
    return Intl.message('Select Station', name: 'searchGa', desc: '', args: []);
  }

  /// `Search Station`
  String get searchGaHint {
    return Intl.message(
      'Search Station',
      name: 'searchGaHint',
      desc: '',
      args: [],
    );
  }

  /// `Train journey`
  String get hanhTrinh {
    return Intl.message('Train journey', name: 'hanhTrinh', desc: '', args: []);
  }

  /// `Boarding pass`
  String get theLenTau {
    return Intl.message('Boarding pass', name: 'theLenTau', desc: '', args: []);
  }

  /// `{soChoTrong} empty slots`
  String soChoTrong(Object soChoTrong) {
    return Intl.message(
      '$soChoTrong empty slots',
      name: 'soChoTrong',
      desc: '',
      args: [soChoTrong],
    );
  }

  /// `Buy tickets by route`
  String get muaVeTheoChang {
    return Intl.message(
      'Buy tickets by route',
      name: 'muaVeTheoChang',
      desc: '',
      args: [],
    );
  }

  /// `Departure timetable`
  String get gioTauGiaVe {
    return Intl.message(
      'Departure timetable',
      name: 'gioTauGiaVe',
      desc: '',
      args: [],
    );
  }

  /// `Started`
  String get tauDaDi {
    return Intl.message('Started', name: 'tauDaDi', desc: '', args: []);
  }

  /// `Cabin`
  String get khoang {
    return Intl.message('Cabin', name: 'khoang', desc: '', args: []);
  }

  /// `Train`
  String get tau {
    return Intl.message('Train', name: 'tau', desc: '', args: []);
  }

  /// `Coach`
  String get toa {
    return Intl.message('Coach', name: 'toa', desc: '', args: []);
  }

  /// `Seat`
  String get cho {
    return Intl.message('Seat', name: 'cho', desc: '', args: []);
  }

  /// `Available`
  String get choTrong {
    return Intl.message('Available', name: 'choTrong', desc: '', args: []);
  }

  /// `selected`
  String get choDangChon {
    return Intl.message('selected', name: 'choDangChon', desc: '', args: []);
  }

  /// `Not available`
  String get choKhongBan {
    return Intl.message(
      'Not available',
      name: 'choKhongBan',
      desc: '',
      args: [],
    );
  }

  /// `For longer journey`
  String get changDaiHon {
    return Intl.message(
      'For longer journey',
      name: 'changDaiHon',
      desc: '',
      args: [],
    );
  }

  /// `1st floor`
  String get floorT1 {
    return Intl.message('1st floor', name: 'floorT1', desc: '', args: []);
  }

  /// `2nd floor`
  String get floorT2 {
    return Intl.message('2nd floor', name: 'floorT2', desc: '', args: []);
  }

  /// `3rd floor`
  String get floorT3 {
    return Intl.message('3rd floor', name: 'floorT3', desc: '', args: []);
  }

  /// `Unit: 1k = 1.000đ. Ticket price includes 1,000 VND passenger insurance`
  String get moTaGiaVe {
    return Intl.message(
      'Unit: 1k = 1.000đ. Ticket price includes 1,000 VND passenger insurance',
      name: 'moTaGiaVe',
      desc: '',
      args: [],
    );
  }

  /// `Mon`
  String get monDay {
    return Intl.message('Mon', name: 'monDay', desc: '', args: []);
  }

  /// `Tue`
  String get tueDay {
    return Intl.message('Tue', name: 'tueDay', desc: '', args: []);
  }

  /// `Wed`
  String get wedDay {
    return Intl.message('Wed', name: 'wedDay', desc: '', args: []);
  }

  /// `Thu`
  String get thuDay {
    return Intl.message('Thu', name: 'thuDay', desc: '', args: []);
  }

  /// `Fri`
  String get friDay {
    return Intl.message('Fri', name: 'friDay', desc: '', args: []);
  }

  /// `Sat`
  String get satDay {
    return Intl.message('Sat', name: 'satDay', desc: '', args: []);
  }

  /// `Sun`
  String get sunDay {
    return Intl.message('Sun', name: 'sunDay', desc: '', args: []);
  }

  /// `Monday`
  String get monDayFull {
    return Intl.message('Monday', name: 'monDayFull', desc: '', args: []);
  }

  /// `Tuesday`
  String get tueDayFull {
    return Intl.message('Tuesday', name: 'tueDayFull', desc: '', args: []);
  }

  /// `Wednesday`
  String get wedDayFull {
    return Intl.message('Wednesday', name: 'wedDayFull', desc: '', args: []);
  }

  /// `Thursday`
  String get thuDayFull {
    return Intl.message('Thursday', name: 'thuDayFull', desc: '', args: []);
  }

  /// `Friday`
  String get friDayFull {
    return Intl.message('Friday', name: 'friDayFull', desc: '', args: []);
  }

  /// `Saturday`
  String get satDayFull {
    return Intl.message('Saturday', name: 'satDayFull', desc: '', args: []);
  }

  /// `Sunday`
  String get sunDayFull {
    return Intl.message('Sunday', name: 'sunDayFull', desc: '', args: []);
  }

  /// `January`
  String get thang1 {
    return Intl.message('January', name: 'thang1', desc: '', args: []);
  }

  /// `February`
  String get thang2 {
    return Intl.message('February', name: 'thang2', desc: '', args: []);
  }

  /// `March`
  String get thang3 {
    return Intl.message('March', name: 'thang3', desc: '', args: []);
  }

  /// `April`
  String get thang4 {
    return Intl.message('April', name: 'thang4', desc: '', args: []);
  }

  /// `May`
  String get thang5 {
    return Intl.message('May', name: 'thang5', desc: '', args: []);
  }

  /// `June`
  String get thang6 {
    return Intl.message('June', name: 'thang6', desc: '', args: []);
  }

  /// `July`
  String get thang7 {
    return Intl.message('July', name: 'thang7', desc: '', args: []);
  }

  /// `August`
  String get thang8 {
    return Intl.message('August', name: 'thang8', desc: '', args: []);
  }

  /// `September`
  String get thang9 {
    return Intl.message('September', name: 'thang9', desc: '', args: []);
  }

  /// `October`
  String get thang10 {
    return Intl.message('October', name: 'thang10', desc: '', args: []);
  }

  /// `November`
  String get thang11 {
    return Intl.message('November', name: 'thang11', desc: '', args: []);
  }

  /// `December `
  String get thang12 {
    return Intl.message('December ', name: 'thang12', desc: '', args: []);
  }

  /// `hours`
  String get hours {
    return Intl.message('hours', name: 'hours', desc: '', args: []);
  }

  /// `minutes`
  String get minutes {
    return Intl.message('minutes', name: 'minutes', desc: '', args: []);
  }

  /// `Soft seat`
  String get ngoiMem {
    return Intl.message('Soft seat', name: 'ngoiMem', desc: '', args: []);
  }

  /// `Hard seat`
  String get ngoiCung {
    return Intl.message('Hard seat', name: 'ngoiCung', desc: '', args: []);
  }

  /// `Room 4 beds`
  String get namKhoang4 {
    return Intl.message('Room 4 beds', name: 'namKhoang4', desc: '', args: []);
  }

  /// `Room 6 beds`
  String get namKhoang6 {
    return Intl.message('Room 6 beds', name: 'namKhoang6', desc: '', args: []);
  }

  /// `Extra seat (plastic chair)`
  String get ghePhu {
    return Intl.message(
      'Extra seat (plastic chair)',
      name: 'ghePhu',
      desc: '',
      args: [],
    );
  }

  /// `Extra seat`
  String get toaGhePhu {
    return Intl.message('Extra seat', name: 'toaGhePhu', desc: '', args: []);
  }

  /// `Tickets order`
  String get donMuaVe {
    return Intl.message('Tickets order', name: 'donMuaVe', desc: '', args: []);
  }

  /// `Selected`
  String get selected {
    return Intl.message('Selected', name: 'selected', desc: '', args: []);
  }

  /// `tickets`
  String get ticket {
    return Intl.message('tickets', name: 'ticket', desc: '', args: []);
  }

  /// `Do not use promotions`
  String get khongSuDungKhuyenMai {
    return Intl.message(
      'Do not use promotions',
      name: 'khongSuDungKhuyenMai',
      desc: '',
      args: [],
    );
  }

  /// `Transaction failed, please try again later`
  String get coLoiKhiGiaoDich {
    return Intl.message(
      'Transaction failed, please try again later',
      name: 'coLoiKhiGiaoDich',
      desc: '',
      args: [],
    );
  }

  /// `Buy up to 10 one-way tickets`
  String get muaToiDa10Ve {
    return Intl.message(
      'Buy up to 10 one-way tickets',
      name: 'muaToiDa10Ve',
      desc: '',
      args: [],
    );
  }

  /// `Only buy 1 train for 1 journey`
  String get mua1DoanTau1HanhTrinh1Lan {
    return Intl.message(
      'Only buy 1 train for 1 journey',
      name: 'mua1DoanTau1HanhTrinh1Lan',
      desc: '',
      args: [],
    );
  }

  /// `Please select departure ticket`
  String get hayChonVeChieuDi {
    return Intl.message(
      'Please select departure ticket',
      name: 'hayChonVeChieuDi',
      desc: '',
      args: [],
    );
  }

  /// `The train has not yet reached the arrival station, the journey end time is`
  String get hayKiemTraLaiGioDenVeDi {
    return Intl.message(
      'The train has not yet reached the arrival station, the journey end time is',
      name: 'hayKiemTraLaiGioDenVeDi',
      desc: '',
      args: [],
    );
  }

  /// `Please select the ticket to purchasea`
  String get vuiLongChonVe {
    return Intl.message(
      'Please select the ticket to purchasea',
      name: 'vuiLongChonVe',
      desc: '',
      args: [],
    );
  }

  /// `Ticket held by someone else`
  String get veDangGiaoDich {
    return Intl.message(
      'Ticket held by someone else',
      name: 'veDangGiaoDich',
      desc: '',
      args: [],
    );
  }

  /// `If you can't keep your ticket, please try another ticket`
  String get giuVeLoi {
    return Intl.message(
      'If you can\'t keep your ticket, please try another ticket',
      name: 'giuVeLoi',
      desc: '',
      args: [],
    );
  }

  /// `Tickets are not yet on sale`
  String get veTauTetChuaBan {
    return Intl.message(
      'Tickets are not yet on sale',
      name: 'veTauTetChuaBan',
      desc: '',
      args: [],
    );
  }

  /// `Tickets are past the online sale time, please buy directly at the counter`
  String get veQuaGioBan {
    return Intl.message(
      'Tickets are past the online sale time, please buy directly at the counter',
      name: 'veQuaGioBan',
      desc: '',
      args: [],
    );
  }

  /// `There are no pricing for this seat yet, please try again later`
  String get chuaCoGiaVe {
    return Intl.message(
      'There are no pricing for this seat yet, please try again later',
      name: 'chuaCoGiaVe',
      desc: '',
      args: [],
    );
  }

  /// `No train found for your trip`
  String get khongTimThayTau {
    return Intl.message(
      'No train found for your trip',
      name: 'khongTimThayTau',
      desc: '',
      args: [],
    );
  }

  /// `Return according to regulations`
  String get doiTraTheoQuyDinh {
    return Intl.message(
      'Return according to regulations',
      name: 'doiTraTheoQuyDinh',
      desc: '',
      args: [],
    );
  }

  /// `Children enjoy discounts on train tickets based on their birthdate from {ngaySinh} until now`
  String treEmHuongUuDaiTu(Object ngaySinh) {
    return Intl.message(
      'Children enjoy discounts on train tickets based on their birthdate from $ngaySinh until now',
      name: 'treEmHuongUuDaiTu',
      desc: '',
      args: [ngaySinh],
    );
  }

  /// `Seniors (only for Vietnammes) enjoy discounts on train tickets based on their birthdate from {ngaySinh} or earlier`
  String nguoiCaoTuoiHuongUuDaiTu(Object ngaySinh) {
    return Intl.message(
      'Seniors (only for Vietnammes) enjoy discounts on train tickets based on their birthdate from $ngaySinh or earlier',
      name: 'nguoiCaoTuoiHuongUuDaiTu',
      desc: '',
      args: [ngaySinh],
    );
  }

  /// `Adult`
  String get nguoiLon {
    return Intl.message('Adult', name: 'nguoiLon', desc: '', args: []);
  }

  /// `Children`
  String get treEm {
    return Intl.message('Children', name: 'treEm', desc: '', args: []);
  }

  /// `Senior citizens (only for Vietnammes)`
  String get nguoiCaoTuoi {
    return Intl.message(
      'Senior citizens (only for Vietnammes)',
      name: 'nguoiCaoTuoi',
      desc: '',
      args: [],
    );
  }

  /// `Student (only for Vietnammes)`
  String get sinhVien {
    return Intl.message(
      'Student (only for Vietnammes)',
      name: 'sinhVien',
      desc: '',
      args: [],
    );
  }

  /// `25% discount on ticket prices for children aged 10 and below`
  String get moTaTreEm {
    return Intl.message(
      '25% discount on ticket prices for children aged 10 and below',
      name: 'moTaTreEm',
      desc: '',
      args: [],
    );
  }

  /// `15% discount on ticket prices for Senior citizens aged 60 and above`
  String get moTaNguoiCaoTuoi {
    return Intl.message(
      '15% discount on ticket prices for Senior citizens aged 60 and above',
      name: 'moTaNguoiCaoTuoi',
      desc: '',
      args: [],
    );
  }

  /// `10% discount on student ticket prices`
  String get moTaSinhVien {
    return Intl.message(
      '10% discount on student ticket prices',
      name: 'moTaSinhVien',
      desc: '',
      args: [],
    );
  }

  /// `Children under 6 years old ride for free and share a seat with accompanying adults (Each adult can accompany a maximum of 2 free-riding children). Age is calculated based on the birthdate and the travel date. When traveling, please carry a birth certificate matching the information provided at the time of ticket purchase`
  String get ghiChuTreEm {
    return Intl.message(
      'Children under 6 years old ride for free and share a seat with accompanying adults (Each adult can accompany a maximum of 2 free-riding children). Age is calculated based on the birthdate and the travel date. When traveling, please carry a birth certificate matching the information provided at the time of ticket purchase',
      name: 'ghiChuTreEm',
      desc: '',
      args: [],
    );
  }

  /// ``
  String get ghiChuSinhVien {
    return Intl.message('', name: 'ghiChuSinhVien', desc: '', args: []);
  }

  /// `Passenger information`
  String get thongTinHanhKhachDiTau {
    return Intl.message(
      'Passenger information',
      name: 'thongTinHanhKhachDiTau',
      desc: '',
      args: [],
    );
  }

  /// `Buyer information`
  String get thongTinNguoiMua {
    return Intl.message(
      'Buyer information',
      name: 'thongTinNguoiMua',
      desc: '',
      args: [],
    );
  }

  /// `Payment methods`
  String get phuongThucThanhToan {
    return Intl.message(
      'Payment methods',
      name: 'phuongThucThanhToan',
      desc: '',
      args: [],
    );
  }

  /// `Please select a payment method for your order`
  String get chonPhuongThucThanhToan {
    return Intl.message(
      'Please select a payment method for your order',
      name: 'chonPhuongThucThanhToan',
      desc: '',
      args: [],
    );
  }

  /// `You have {countdown} left to complete`
  String countdownPayment(Object countdown) {
    return Intl.message(
      'You have $countdown left to complete',
      name: 'countdownPayment',
      desc: '',
      args: [countdown],
    );
  }

  /// `Scan the QR code to pay`
  String get thucHienThanhToanQR {
    return Intl.message(
      'Scan the QR code to pay',
      name: 'thucHienThanhToanQR',
      desc: '',
      args: [],
    );
  }

  /// `Using card to pay`
  String get thucHienThanhToanThe {
    return Intl.message(
      'Using card to pay',
      name: 'thucHienThanhToanThe',
      desc: '',
      args: [],
    );
  }

  /// `Back and Create new payment`
  String get paymentAgain {
    return Intl.message(
      'Back and Create new payment',
      name: 'paymentAgain',
      desc: '',
      args: [],
    );
  }

  /// `Price`
  String get tienVe {
    return Intl.message('Price', name: 'tienVe', desc: '', args: []);
  }

  /// `Amount`
  String get thanhTien {
    return Intl.message('Amount', name: 'thanhTien', desc: '', args: []);
  }

  /// `Pay`
  String get thanhToan {
    return Intl.message('Pay', name: 'thanhToan', desc: '', args: []);
  }

  /// `Buyer name`
  String get tenNguoiMua {
    return Intl.message('Buyer name', name: 'tenNguoiMua', desc: '', args: []);
  }

  /// `Buyer's name on invoice`
  String get tenNguoiMuaHoaDon {
    return Intl.message(
      'Buyer\'s name on invoice',
      name: 'tenNguoiMuaHoaDon',
      desc: '',
      args: [],
    );
  }

  /// `Enter the Passport/ID card of the ticket buyer`
  String get giayToNguoiMua {
    return Intl.message(
      'Enter the Passport/ID card of the ticket buyer',
      name: 'giayToNguoiMua',
      desc: '',
      args: [],
    );
  }

  /// `Phone number`
  String get soDienThoai {
    return Intl.message(
      'Phone number',
      name: 'soDienThoai',
      desc: '',
      args: [],
    );
  }

  /// `Email`
  String get email {
    return Intl.message('Email', name: 'email', desc: '', args: []);
  }

  /// `Booking code`
  String get bookingCode {
    return Intl.message(
      'Booking code',
      name: 'bookingCode',
      desc: '',
      args: [],
    );
  }

  /// `Total amount`
  String get tongSoTien {
    return Intl.message('Total amount', name: 'tongSoTien', desc: '', args: []);
  }

  /// `Passenger Type`
  String get chonDoiTuong {
    return Intl.message(
      'Passenger Type',
      name: 'chonDoiTuong',
      desc: '',
      args: [],
    );
  }

  /// `Ticket cart`
  String get ticketCart {
    return Intl.message('Ticket cart', name: 'ticketCart', desc: '', args: []);
  }

  /// `Ticket cart is empty`
  String get emptyCart {
    return Intl.message(
      'Ticket cart is empty',
      name: 'emptyCart',
      desc: '',
      args: [],
    );
  }

  /// `Select promotions`
  String get chonKhuyenmai {
    return Intl.message(
      'Select promotions',
      name: 'chonKhuyenmai',
      desc: '',
      args: [],
    );
  }

  /// `Enter the Full name of the passenger *`
  String get hintNhapNguoiDi {
    return Intl.message(
      'Enter the Full name of the passenger *',
      name: 'hintNhapNguoiDi',
      desc: '',
      args: [],
    );
  }

  /// `Enter the Passport/ID card of the passenger *`
  String get hintNhapGiayTo {
    return Intl.message(
      'Enter the Passport/ID card of the passenger *',
      name: 'hintNhapGiayTo',
      desc: '',
      args: [],
    );
  }

  /// `Student card number - Only for Vietnammes`
  String get hintNhapTheSinhVien {
    return Intl.message(
      'Student card number - Only for Vietnammes',
      name: 'hintNhapTheSinhVien',
      desc: '',
      args: [],
    );
  }

  /// `Date of birth of the passenger`
  String get hintNhapNgaySinh {
    return Intl.message(
      'Date of birth of the passenger',
      name: 'hintNhapNgaySinh',
      desc: '',
      args: [],
    );
  }

  /// `Child must be travel with adult`
  String get hintNhapMaVeNguoiLon {
    return Intl.message(
      'Child must be travel with adult',
      name: 'hintNhapMaVeNguoiLon',
      desc: '',
      args: [],
    );
  }

  /// `Confirm ticket purchase`
  String get xacNhanDonMuaVe {
    return Intl.message(
      'Confirm ticket purchase',
      name: 'xacNhanDonMuaVe',
      desc: '',
      args: [],
    );
  }

  /// `Payment for tickets`
  String get thanhToanDonMuaVe {
    return Intl.message(
      'Payment for tickets',
      name: 'thanhToanDonMuaVe',
      desc: '',
      args: [],
    );
  }

  /// `Tickets have expired, please remove them from the ticket cart`
  String get hetHanGiuVe {
    return Intl.message(
      'Tickets have expired, please remove them from the ticket cart',
      name: 'hetHanGiuVe',
      desc: '',
      args: [],
    );
  }

  /// `Please enter train passenger information`
  String get vuiLongNhapThongTinHanhKhachDiTau {
    return Intl.message(
      'Please enter train passenger information',
      name: 'vuiLongNhapThongTinHanhKhachDiTau',
      desc: '',
      args: [],
    );
  }

  /// `Please enter the buyer's contact phone number`
  String get vuiLongNhapSoDienThoai {
    return Intl.message(
      'Please enter the buyer\'s contact phone number',
      name: 'vuiLongNhapSoDienThoai',
      desc: '',
      args: [],
    );
  }

  /// `For invoices entering [Company], it is required to enter [Address]`
  String get vuiLongNhapHoaDonCongTyDiaChi {
    return Intl.message(
      'For invoices entering [Company], it is required to enter [Address]',
      name: 'vuiLongNhapHoaDonCongTyDiaChi',
      desc: '',
      args: [],
    );
  }

  /// `In invoices with [Tax Code] entered, it is required to enter [Company] or [Buyer]`
  String get vuiLongNhapHoaDonCongTyHoacNguoiMua {
    return Intl.message(
      'In invoices with [Tax Code] entered, it is required to enter [Company] or [Buyer]',
      name: 'vuiLongNhapHoaDonCongTyHoacNguoiMua',
      desc: '',
      args: [],
    );
  }

  /// `If an invoice has [Tax Code] entered, it is required to enter [Address]`
  String get vuiLongNhapHoaDonMSTDiaChi {
    return Intl.message(
      'If an invoice has [Tax Code] entered, it is required to enter [Address]',
      name: 'vuiLongNhapHoaDonMSTDiaChi',
      desc: '',
      args: [],
    );
  }

  /// ` character length is too large`
  String get kiemTraMaxLength {
    return Intl.message(
      ' character length is too large',
      name: 'kiemTraMaxLength',
      desc: '',
      args: [],
    );
  }

  /// `Please choose the correct payment method, after this time you cannot change the payment for this order anymore`
  String get lastPayment {
    return Intl.message(
      'Please choose the correct payment method, after this time you cannot change the payment for this order anymore',
      name: 'lastPayment',
      desc: '',
      args: [],
    );
  }

  /// `Do you need more time?`
  String get needExtraTime {
    return Intl.message(
      'Do you need more time?',
      name: 'needExtraTime',
      desc: '',
      args: [],
    );
  }

  /// `Invoice`
  String get xuatHoaDon {
    return Intl.message('Invoice', name: 'xuatHoaDon', desc: '', args: []);
  }

  /// `Tax code is not in correct format`
  String get maSoThueKhongDungDinhDang {
    return Intl.message(
      'Tax code is not in correct format',
      name: 'maSoThueKhongDungDinhDang',
      desc: '',
      args: [],
    );
  }

  /// `Customers do not enter invoice information, Vietnam Railways will issue an electronic invoice according to purchase information immediately upon ticket issuance.`
  String get noteKhongXuatHoaDon {
    return Intl.message(
      'Customers do not enter invoice information, Vietnam Railways will issue an electronic invoice according to purchase information immediately upon ticket issuance.',
      name: 'noteKhongXuatHoaDon',
      desc: '',
      args: [],
    );
  }

  /// `The system will issue an electronic invoice immediately upon ticket issuance. Please check and fill in all invoice information completely and accurately. We have the right to refuse to process requests arising from adjusting customer invoice information.`
  String get noteKiemTraTTHoaDon {
    return Intl.message(
      'The system will issue an electronic invoice immediately upon ticket issuance. Please check and fill in all invoice information completely and accurately. We have the right to refuse to process requests arising from adjusting customer invoice information.',
      name: 'noteKiemTraTTHoaDon',
      desc: '',
      args: [],
    );
  }

  /// `Company name`
  String get congTy {
    return Intl.message('Company name', name: 'congTy', desc: '', args: []);
  }

  /// `Company address`
  String get diaChi {
    return Intl.message('Company address', name: 'diaChi', desc: '', args: []);
  }

  /// `Tax code`
  String get maSoThue {
    return Intl.message('Tax code', name: 'maSoThue', desc: '', args: []);
  }

  /// `Buyer name`
  String get nguoiMuaHang {
    return Intl.message('Buyer name', name: 'nguoiMuaHang', desc: '', args: []);
  }

  /// `Scan this QR code to download tickets to your phone`
  String get scanQRToGetTicket {
    return Intl.message(
      'Scan this QR code to download tickets to your phone',
      name: 'scanQRToGetTicket',
      desc: '',
      args: [],
    );
  }

  /// `Payment success`
  String get muaVeThanhCong {
    return Intl.message(
      'Payment success',
      name: 'muaVeThanhCong',
      desc: '',
      args: [],
    );
  }

  /// `Page will close after`
  String get closeAfter {
    return Intl.message(
      'Page will close after',
      name: 'closeAfter',
      desc: '',
      args: [],
    );
  }

  /// `Please download your ticket now!`
  String get vuiLongTaiVe {
    return Intl.message(
      'Please download your ticket now!',
      name: 'vuiLongTaiVe',
      desc: '',
      args: [],
    );
  }

  /// `View ticket`
  String get viewPdfTicket {
    return Intl.message(
      'View ticket',
      name: 'viewPdfTicket',
      desc: '',
      args: [],
    );
  }

  /// `Good Luck`
  String get goodLuck {
    return Intl.message('Good Luck', name: 'goodLuck', desc: '', args: []);
  }

  /// `No data`
  String get noData {
    return Intl.message('No data', name: 'noData', desc: '', args: []);
  }

  /// `Ticket information`
  String get ticketInfor {
    return Intl.message(
      'Ticket information',
      name: 'ticketInfor',
      desc: '',
      args: [],
    );
  }

  /// `Login`
  String get login {
    return Intl.message('Login', name: 'login', desc: '', args: []);
  }

  /// `Version`
  String get version {
    return Intl.message('Version', name: 'version', desc: '', args: []);
  }

  /// `Support`
  String get support {
    return Intl.message('Support', name: 'support', desc: '', args: []);
  }

  /// ` Enter account...`
  String get nhapTaiKhoan {
    return Intl.message(
      ' Enter account...',
      name: 'nhapTaiKhoan',
      desc: '',
      args: [],
    );
  }

  /// `Please enter account`
  String get vuiLongNhapTaiKhoan {
    return Intl.message(
      'Please enter account',
      name: 'vuiLongNhapTaiKhoan',
      desc: '',
      args: [],
    );
  }

  /// `Enter password...`
  String get nhapMatKhau {
    return Intl.message(
      'Enter password...',
      name: 'nhapMatKhau',
      desc: '',
      args: [],
    );
  }

  /// `Please enter password`
  String get vuiLongNhapMatKhau {
    return Intl.message(
      'Please enter password',
      name: 'vuiLongNhapMatKhau',
      desc: '',
      args: [],
    );
  }

  /// `Password minimum 6 characters`
  String get doDaiMatKhauToiThieu {
    return Intl.message(
      'Password minimum 6 characters',
      name: 'doDaiMatKhauToiThieu',
      desc: '',
      args: [],
    );
  }

  /// `Remember password`
  String get ghiNhoMatKhau {
    return Intl.message(
      'Remember password',
      name: 'ghiNhoMatKhau',
      desc: '',
      args: [],
    );
  }

  /// `Show password`
  String get showPassword {
    return Intl.message(
      'Show password',
      name: 'showPassword',
      desc: '',
      args: [],
    );
  }

  /// `Hide password`
  String get hidePassword {
    return Intl.message(
      'Hide password',
      name: 'hidePassword',
      desc: '',
      args: [],
    );
  }

  /// `Phiên đăng nhập của bạn đã hết hạn, vui lòng đăng nhập lại!`
  String get phienDangNhapHetHan {
    return Intl.message(
      'Phiên đăng nhập của bạn đã hết hạn, vui lòng đăng nhập lại!',
      name: 'phienDangNhapHetHan',
      desc: '',
      args: [],
    );
  }

  /// `Thông báo`
  String get thongBao {
    return Intl.message('Thông báo', name: 'thongBao', desc: '', args: []);
  }

  /// `Đóng`
  String get dongThongBao {
    return Intl.message('Đóng', name: 'dongThongBao', desc: '', args: []);
  }

  /// `The device has no network or 3G-4G connection, please check the connection again!`
  String get khongCoInternet {
    return Intl.message(
      'The device has no network or 3G-4G connection, please check the connection again!',
      name: 'khongCoInternet',
      desc: '',
      args: [],
    );
  }

  /// `Personal information`
  String get thongTinCaNhan {
    return Intl.message(
      'Personal information',
      name: 'thongTinCaNhan',
      desc: '',
      args: [],
    );
  }

  /// `Full name`
  String get hoTen {
    return Intl.message('Full name', name: 'hoTen', desc: '', args: []);
  }

  /// `birth day`
  String get ngaySinh {
    return Intl.message('birth day', name: 'ngaySinh', desc: '', args: []);
  }

  /// `Sex`
  String get gioiTinh {
    return Intl.message('Sex', name: 'gioiTinh', desc: '', args: []);
  }

  /// `Object`
  String get doiTuong {
    return Intl.message('Object', name: 'doiTuong', desc: '', args: []);
  }

  /// `Phone number`
  String get soDienThoai1 {
    return Intl.message(
      'Phone number',
      name: 'soDienThoai1',
      desc: '',
      args: [],
    );
  }

  /// `Enter phone number`
  String get nhapSoDienThoai {
    return Intl.message(
      'Enter phone number',
      name: 'nhapSoDienThoai',
      desc: '',
      args: [],
    );
  }

  /// `Position`
  String get chucVu {
    return Intl.message('Position', name: 'chucVu', desc: '', args: []);
  }

  /// `Enter position`
  String get nhapchucVu {
    return Intl.message(
      'Enter position',
      name: 'nhapchucVu',
      desc: '',
      args: [],
    );
  }

  /// `Unit`
  String get donVi {
    return Intl.message('Unit', name: 'donVi', desc: '', args: []);
  }

  /// `Enter unit`
  String get nhapDonVi {
    return Intl.message('Enter unit', name: 'nhapDonVi', desc: '', args: []);
  }

  /// `Account`
  String get taikhoanDangNhap {
    return Intl.message(
      'Account',
      name: 'taikhoanDangNhap',
      desc: '',
      args: [],
    );
  }

  /// `Unknown`
  String get khongXacDinh {
    return Intl.message('Unknown', name: 'khongXacDinh', desc: '', args: []);
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'vi'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
