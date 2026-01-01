import 'package:get/get.dart';
import '../Presentation/AllScreen/Authentication/LoginScreen.dart';
import '../Presentation/AllScreen/Authentication/SignupScreen.dart';
import '../Presentation/AllScreen/Authentication/ForgetScreen.dart';
import '../Presentation/AllScreen/Home/LandingScreen.dart';
import '../Presentation/AllScreen/Home/BottomNavbar.dart';
import '../Presentation/AllScreen/Home/CartScreen.dart';
import '../Presentation/AllScreen/Home/CheckoutScreen.dart';
import '../Presentation/AllScreen/Home/OrderConfirmationScreen.dart';
import '../Presentation/AllScreen/Order/MyOrder.dart';
import '../Presentation/AllScreen/Order/OrderDetailScreen.dart';
import '../Presentation/AllScreen/Order/OrderCreateScreen.dart';
import '../Presentation/AllScreen/Auction/MyAuction.dart';
import '../Presentation/AllScreen/Auction/auction_detail_screen.dart';
import '../Presentation/AllScreen/Auction/CreateAuction.dart';
import '../Presentation/AllScreen/Auction/BiddingPageScreen.dart';
import '../Presentation/AllScreen/Bid/MyBid.dart';
import '../Presentation/AllScreen/Bid/BidDetailScreen.dart';
import '../Presentation/AllScreen/Requisition/PonnoRequizition.dart';
import '../Presentation/AllScreen/Requisition/PonnoRequisitionDetails.dart';
import '../Presentation/AllScreen/Requisition/PonnoRequisitionBidDone.dart';
import '../Presentation/AllScreen/Supplier/Onboard/OnboardType.dart';
import '../Presentation/AllScreen/Supplier/Onboard/FarmerOnboard.dart';
import '../Presentation/AllScreen/Supplier/Onboard/BepariOnboard.dart';
import '../Presentation/AllScreen/Supplier/SupplierList.dart';
import '../Presentation/AllScreen/UpdatePrice/UpdatePrice.dart';
import '../Presentation/AllScreen/Notification/NotificationScreen.dart';
import '../Presentation/AllScreen/Notification/SendNotification.dart';
import '../Presentation/AllScreen/Notification/test_notification_sender.dart';
import '../Presentation/AllScreen/Notification/notification_demo_screen.dart';
import '../Presentation/AllScreen/Product/DirectProductPurchaseScreen.dart';

class AppRoutes {
  static const String LANDINGSCREEN = "/";
  static const String LOGINSCREEN = "/loginscreen";
  static const String REGISTERSCREEN = "/registerscreen";
  static const String FORGETSCREEN = "/forgetscreen";
  static const String BOTTOMNAVBAR = "/bottomnavbar";
  static const String CARTSCREEN = "/cart";
  static const String CHECKOUTSCREEN = "/checkout";
  static const String ORDERCONFIRMATIONSCREEN = "/orderconfirmation";
  static const String MYORDER = "/myorder";
  static const String ORDERDETAILSCREEN = "/orderdetail";
  static const String ORDERCREATE = "/ordercreate";
  static const String MYAUCTION = "/myauction";
  static const String AUCTIONDETAIL = "/auctiondetail";
  static const String CREATEAUCTION = "/createauction";
  static const String BIDDINGPAGE = "/biddingpage";
  static const String MYBID = "/mybid";
  static const String BIDDETAIL = "/biddetail";
  static const String PONNOREQUISITION = "/ponnorequisition";
  static const String PONNOREQUISITIONDETAILS = "/ponnorequisitiondetails";
  static const String PONNOREQUISITIONBIDDONE = "/ponnorequisitionbiddone";
  static const String ONBOARDTYPE = "/onboardtype";
  static const String FARMERONBOARD = "/farmeronboard";
  static const String BEPARIONBOARD = "/beparionboard";
  static const String SUPPLIERLIST = "/supplierlist";
  static const String UPDATEPRICE = "/updateprice";
  static const String NOTIFICATIONSCREEN = "/notificationscreen";
  static const String SENDNOTIFICATION = "/sendnotification";
  static const String TESTNOTIFICATIONSENDER = "/testnotificationsender";
  static const String NOTIFICATIONDEMO = "/notificationdemo";
  static const String DIRECTPRODUCTPURCHASE = "/directproductpurchase";

  static List<GetPage> routes = [
    GetPage(name: LANDINGSCREEN, page: () => LandingScreen()),
    GetPage(name: LOGINSCREEN, page: () => LoginScreen()),
    GetPage(name: REGISTERSCREEN, page: () => SignupScreen()),
    GetPage(name: FORGETSCREEN, page: () => ForgetScreen()),
    GetPage(name: BOTTOMNAVBAR, page: () => BottomNavbar()),
    GetPage(name: CARTSCREEN, page: () => CartScreen()),
    GetPage(name: CHECKOUTSCREEN, page: () => CheckoutScreen()),
    GetPage(
        name: ORDERCONFIRMATIONSCREEN, page: () => OrderConfirmationScreen()),
    GetPage(name: MYORDER, page: () => MyOrder()),
    GetPage(
        name: ORDERDETAILSCREEN,
        page: () => OrderDetailScreen(
            orderId: Get.parameters['orderId'] != null
                ? int.parse(Get.parameters['orderId']!)
                : 0)),
    GetPage(name: ORDERCREATE, page: () => OrderCreateScreen()),
    GetPage(name: MYAUCTION, page: () => MyAuction()),
    GetPage(
        name: AUCTIONDETAIL,
        page: () => AuctionDetailScreen(
            auctionId: Get.parameters['auctionId'] != null
                ? int.parse(Get.parameters['auctionId']!)
                : 0)),
    GetPage(name: CREATEAUCTION, page: () => CreateAuction()),
    GetPage(
        name: BIDDINGPAGE,
        page: () => BiddingPageScreen(
            auctionId: Get.parameters['auctionId'] != null
                ? int.parse(Get.parameters['auctionId']!)
                : 0)),
    GetPage(name: MYBID, page: () => MyBid()),
    GetPage(
        name: BIDDETAIL,
        page: () => BidDetailScreen(
            bidId: Get.parameters['bidId'] != null
                ? int.parse(Get.parameters['bidId']!)
                : 0,
            auctionId: Get.parameters['auctionId'] != null
                ? int.parse(Get.parameters['auctionId']!)
                : 0)),
    GetPage(name: PONNOREQUISITION, page: () => PonnoRequisition()),
    GetPage(
        name: PONNOREQUISITIONDETAILS,
        page: () => PonnoRequisitionDetails(
            requisitionId: Get.parameters['requisitionId'] != null
                ? int.parse(Get.parameters['requisitionId']!)
                : 0)),
    GetPage(
        name: PONNOREQUISITIONBIDDONE, page: () => PonnoRequisitionBidDone()),
    GetPage(name: ONBOARDTYPE, page: () => SupplierOnboardType()),
    GetPage(name: FARMERONBOARD, page: () => FarmerOnboard()),
    GetPage(name: BEPARIONBOARD, page: () => BepariOnboard()),
    GetPage(name: SUPPLIERLIST, page: () => SupplierList()),
    GetPage(name: UPDATEPRICE, page: () => UpdatePrice()),
    GetPage(name: NOTIFICATIONSCREEN, page: () => NotificationScreen()),
    GetPage(name: SENDNOTIFICATION, page: () => SendNotification()),
    GetPage(name: TESTNOTIFICATIONSENDER, page: () => TestNotificationSender()),
    GetPage(name: NOTIFICATIONDEMO, page: () => NotificationDemoScreen()),
    GetPage(
        name: DIRECTPRODUCTPURCHASE, page: () => DirectProductPurchaseScreen()),
  ];
}
