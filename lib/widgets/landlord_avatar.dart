import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/landlord_provider.dart';
import '../screens/landlord/edit_landlord_screen.dart';

class LandlordAvatar extends StatelessWidget {
  final double radius;
  const LandlordAvatar({super.key, this.radius = 22.0});

  @override
  Widget build(BuildContext context) {
    return Consumer<LandlordProvider>(
      builder: (context, provider, _) {
        final landlord = provider.landlord;
        final hasImage = landlord?.profilePhotoPath != null && landlord!.profilePhotoPath!.isNotEmpty;
        
        File? imageFile;
        bool fileExists = false;
        
        if (hasImage) {
          imageFile = File(landlord.profilePhotoPath!);
          fileExists = imageFile.existsSync();
        }

        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const EditLandlordScreen()),
          ),
          child: CircleAvatar(
            radius: radius,
            backgroundColor: const Color(0xFF2962FF),
            backgroundImage: (hasImage && fileExists) 
                ? FileImage(imageFile!) 
                : null,
            child: (!hasImage || !fileExists)
                ? Text(
                    landlord != null
                        ? landlord.fullName.isNotEmpty
                            ? landlord.fullName[0].toUpperCase()
                            : 'M'
                        : 'M',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  )
                : null,
          ),
        );
      },
    );
  }
}
