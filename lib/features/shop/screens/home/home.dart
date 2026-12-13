import 'package:flutter/material.dart';
import 'package:grocery_app/common/widgets/custom_shapes/container/primary_header_container.dart';
import 'package:grocery_app/common/widgets/text/heading_section.dart';
import 'package:grocery_app/features/shop/screens/home/widgets/custom_search_bar.dart';
import 'package:grocery_app/features/shop/screens/home/widgets/home_app_bar.dart';
import 'package:grocery_app/utils/constants/assets_const.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:grocery_app/utils/constants/size.dart';
import 'package:grocery_app/utils/constants/text_string.dart';
import 'package:iconsax/iconsax.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            EAppCurvedHeader(
              child: Column(
                children: [
                  HomeAppBar(),
                  SizedBox(
                    height: EAppSizes.spaceBtSections,
                  ),
                  CustomSearchBar(
                    text: 'Search in Store',
                  ),
                  SizedBox(
                    height: EAppSizes.spaceBtSections,
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: EAppSizes.defaultSpace),
                    child: Column(
                      children: [
                        EAppHeadingSection(
                          title: EAppTextString.popularCategory,
                          showActionBtn: false,
                        ),
                        SizedBox(
                          height: EAppSizes.spaceBtItems,
                        ),
                        SizedBox(
                          height: 50,
                          child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              shrinkWrap: true,
                              itemCount: 6,
                              itemBuilder: (_, index) {
                                return Column(
                                  children: [
                                    Container(
                                      height: 56,
                                      width: 56,
                                      padding: EdgeInsets.all(EAppSizes.sm),
                                      decoration: BoxDecoration(
                                          color: EAppColor.white,
                                          borderRadius:
                                              BorderRadius.circular(100)),
                                      child: Center(
                                        child: Image.asset(EAppAssetsConst.car),
                                      ),
                                    )
                                  ],
                                );
                              }),
                        )
                      ],
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
