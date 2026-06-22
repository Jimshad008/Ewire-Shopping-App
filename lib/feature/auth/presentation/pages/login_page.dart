import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../products/presentation/pages/product_list_page.dart';
import '../../../../core/common/loader.dart';
import '../../../../core/utils/show_snackbar.dart';
import '../bloc/auth_bloc.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SizedBox(
        width: 1.sw,
        height: 1.sh,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SizedBox(
              width: 0.7.sw,
              height: 0.3.sh,
              child: Image.asset("assets/ewire_logo.png"),
            ),
            Column(
              children: [
                BlocConsumer<AuthBloc, AuthState>(
                  listener: (context, state) async {
                    if (state is AuthFailure) {
                      showSnackBar(context, state.message.toString());
                    } else if (state is AuthSuccess2) {
                      final SharedPreferences local =
                          await SharedPreferences.getInstance();
                      local.setString("uid", state.success);
                      String data = local.getString("data") ?? "";
                      showSnackBar(context, "Login Successful");
                      Navigator.pushAndRemoveUntil(
                        context,
                        CupertinoPageRoute(
                          builder: (context) => ProductListPage(
                            id: state.success.toString(),
                            data: data,
                          ),
                        ),
                        (route) => false,
                      );
                    }
                  },
                  builder: (context, state) {
                    if (state is AuthLoading) {
                      return const Loader();
                    } else {
                      return GestureDetector(
                        onTap: () {
                          context.read<AuthBloc>().add(AuthGoogleLogin());
                        },
                        child: Container(
                          width: 0.85.sw,
                          height: 56.h,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xF24185F3), Color(0xFF4185F3)],
                            ),
                            borderRadius: BorderRadius.circular(28.r),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              SizedBox(
                                width: 32.w,
                                height: 32.h,
                                child: Image.asset("assets/google_logo.png"),
                              ),
                              SizedBox(
                                width: 0.6.sw,
                                child: Center(
                                  child: Text(
                                    "Google      ",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      fontSize: 18.sp,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                  },
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
