import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_flow/core/theme/app_theme.dart';
import 'package:delivery_flow/features/address/data/models/delivery_address.dart';
import 'package:delivery_flow/features/address/presentation/controllers/address_controller.dart';
import 'package:delivery_flow/features/address/presentation/screens/saved_addresses_screen.dart';
import 'package:delivery_flow/features/address/presentation/widgets/add_edit_address_sheet.dart';
import 'package:delivery_flow/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:delivery_flow/features/profile/presentation/screens/profile_screen.dart';
import 'package:delivery_flow/features/notifications/presentation/controllers/notification_controller.dart';

void main() {
  group('Week 13: Multi-Address & Geofenced Drop-Off Manager Tests', () {
    setUp(() {
      NotificationController.instance.dismissHeadsUp();
      AddressController.instance.resetForTesting();
    });

    tearDown(() {
      NotificationController.instance.dismissHeadsUp();
      AddressController.instance.resetForTesting();
    });

    test(
      'AddressController manages lifecycle, defaults, and active selection',
      () {
        final controller = AddressController.instance;

        expect(controller.addresses.length, equals(3));
        expect(controller.activeAddress.label, equals('Home'));
        expect(controller.activeAddress.isDefault, isTrue);
        expect(controller.defaultAddress.id, equals('addr-home'));

        // Switch active address
        controller.setActiveAddress('addr-work');
        expect(controller.activeAddress.label, equals('Work Office'));
        expect(controller.activeAddress.gateCode, equals('#8821'));

        // Add a new address
        const newAddr = DeliveryAddress(
          id: 'addr-beach',
          label: 'Beach Villa',
          type: AddressType.other,
          streetAddress: '55 Ocean View Drive',
          unitOrApt: 'Villa #3',
          city: 'Metro City',
          dropOffPreference: DropOffPreference.meetAtDoor,
          requirePhotoProof: true,
          instructions: 'Gate code 1234, walk up front steps',
        );

        controller.addAddress(newAddr);
        expect(controller.addresses.length, equals(4));
        expect(controller.addresses.any((a) => a.id == 'addr-beach'), isTrue);

        // Update address
        final updatedBeach = newAddr.copyWith(
          instructions: 'Updated: Leave by the garden gate',
          gateCode: '#9999',
        );
        controller.updateAddress(updatedBeach);
        final found = controller.addresses.firstWhere(
          (a) => a.id == 'addr-beach',
        );
        expect(found.instructions, equals('Updated: Leave by the garden gate'));
        expect(found.gateCode, equals('#9999'));

        // Set default address
        controller.setDefaultAddress('addr-beach');
        expect(controller.defaultAddress.id, equals('addr-beach'));
        expect(
          controller.addresses.firstWhere((a) => a.id == 'addr-home').isDefault,
          isFalse,
        );

        // Delete address
        controller.deleteAddress('addr-beach');
        expect(controller.addresses.length, equals(3));
        expect(controller.addresses.any((a) => a.id == 'addr-beach'), isFalse);
      },
    );

    testWidgets(
      'SavedAddressesScreen renders all cards, badges, and delete flow',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SavedAddressesScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Saved Addresses'), findsOneWidget);
        expect(find.text('Home'), findsOneWidget);
        expect(find.text('Work Office'), findsOneWidget);
        expect(find.text('Fitness Club'), findsOneWidget);
        expect(find.text('DEFAULT'), findsOneWidget);
        expect(find.text('Gate: #4029'), findsOneWidget);
        expect(find.text('📸 Photo Required'), findsWidgets);

        // Test Delete dialog
        final deleteButtons = find.byTooltip('Delete');
        expect(deleteButtons, findsWidgets);
        await tester.tap(deleteButtons.last); // Delete Fitness Club
        await tester.pumpAndSettle();

        expect(find.text('Delete Address?'), findsOneWidget);
        expect(find.textContaining('Fitness Club'), findsWidgets);

        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();

        expect(AddressController.instance.addresses.length, equals(2));
        expect(find.text('Fitness Club'), findsNothing);

        NotificationController.instance.dismissHeadsUp();
      },
    );

    testWidgets(
      'AddEditAddressSheet validates and saves new delivery address',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(body: AddEditAddressSheet()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Add New Address'), findsOneWidget);
        expect(find.text('Location Type'), findsOneWidget);

        // Select Gym type
        await tester.tap(find.text('Gym'));
        await tester.pumpAndSettle();

        // Enter Street address
        await tester.enterText(
          find.widgetWithText(TextField, 'e.g. 102 Sunset Boulevard'),
          '400 Broadway Ave',
        );

        // Enter Apt
        await tester.enterText(
          find.widgetWithText(TextField, 'e.g. Apt 4B'),
          'Suite 500',
        );

        // Save Address
        await tester.tap(find.text('Add Address'));
        await tester.pumpAndSettle();

        // Verify added
        final controller = AddressController.instance;
        expect(
          controller.addresses.any(
            (a) => a.streetAddress == '400 Broadway Ave',
          ),
          isTrue,
        );

        NotificationController.instance.dismissHeadsUp();
      },
    );

    testWidgets(
      'CheckoutScreen renders saved addresses and supports Manage button navigation',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(theme: AppTheme.lightTheme, home: const CheckoutScreen()),
        );
        await tester.pumpAndSettle();

        expect(find.text('Delivery Address'), findsOneWidget);
        expect(find.text('Manage'), findsOneWidget);
        expect(find.text('Home'), findsOneWidget);
        expect(find.text('Work Office'), findsOneWidget);

        // Tap on Work Office to select it
        await tester.tap(find.text('Work Office'));
        await tester.pumpAndSettle();

        expect(
          AddressController.instance.activeAddress.label,
          equals('Work Office'),
        );

        // Tap Manage to navigate to SavedAddressesScreen
        await tester.tap(find.text('Manage'));
        await tester.pumpAndSettle();

        expect(find.byType(SavedAddressesScreen), findsOneWidget);
        expect(find.text('Select Delivery Address'), findsOneWidget);

        NotificationController.instance.dismissHeadsUp();
      },
    );

    testWidgets(
      'ProfileScreen displays dynamic saved addresses count and navigates',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(theme: AppTheme.lightTheme, home: const ProfileScreen()),
        );
        await tester.pumpAndSettle();

        expect(find.text('Saved Addresses'), findsOneWidget);
        expect(find.text('3 saved locations'), findsOneWidget);

        // Tap to navigate
        await tester.tap(find.text('Saved Addresses'));
        await tester.pumpAndSettle();

        expect(find.byType(SavedAddressesScreen), findsOneWidget);
        expect(find.text('Saved Addresses'), findsOneWidget);

        NotificationController.instance.dismissHeadsUp();
      },
    );
  });
}
