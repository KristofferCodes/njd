import 'package:flutter/material.dart';

class EmailVerificationArguments {
  final String userId;

  EmailVerificationArguments({required this.userId});
}

class PasswordOtpArgs {
  final String email;

  PasswordOtpArgs({required this.email});
}

class RegisterArgs {
  final String userType;

  RegisterArgs({required this.userType});
}

class EmailConfirmArgs {
  final String userType;
  final String email;
  final String? action;

  EmailConfirmArgs({required this.userType, required this.email, this.action});
}

class CreatePasswordArgs {
  final String userType;
  final String email;

  CreatePasswordArgs({required this.userType, required this.email});
}

class NewPasswordArgs {
  final String email, token;

  NewPasswordArgs({required this.email, required this.token});
}

class SuccessPageArgs {
  final String title;
  final String description;
  final VoidCallback? onPressed;

  SuccessPageArgs({
    required this.title,
    required this.description,
    this.onPressed,
  });
}

class ServerArgs {
  final int? initialIndex; // Which tab to show initially (0-4)
  final bool checkForDrafts; // Whether to check for draft date requests

  ServerArgs({
    this.initialIndex,
    this.checkForDrafts =
        false, // Default to false to prevent unnecessary checks
  });
}


// class ProductDetailArguments {
//   final String productId;
//   final String productName;
//   final double price;
//   final String? imageUrl;
  
//   ProductDetailArguments({
//     required this.productId,
//     required this.productName,
//     required this.price,
//     this.imageUrl,
//   });
// }

// class OrderConfirmationArguments {
//   final String orderId;
//   final List<CartItem> items;
//   final double totalAmount;
//   final DateTime orderDate;
//   final Function(String)? onOrderTracked;
  
//   OrderConfirmationArguments({
//     required this.orderId,
//     required this.items,
//     required this.totalAmount,
//     required this.orderDate,
//     this.onOrderTracked,
//   });
// }

// class SearchArguments {
//   final String? initialQuery;
//   final List<String>? categories;
//   final Map<String, dynamic>? filters;
  
//   SearchArguments({
//     this.initialQuery,
//     this.categories,
//     this.filters,
//   });
// }

// class ChatArguments {
//   final String chatId;
//   final UserModel otherUser;
//   final List<Message>? previousMessages;
  
//   ChatArguments({
//     required this.chatId,
//     required this.otherUser,
//     this.previousMessages,
//   });
// }