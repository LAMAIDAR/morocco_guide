import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/app_theme.dart';
import '../../services/app_texts.dart';
import '../../services/api_service.dart';
import '../../services/data_service.dart';
import '../../models/city.dart';
import '../../models/place.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _favCount = 0;
  bool _uploadingPhoto = false;

  @override
  void initState() { super.initState(); _loadFavCount(); }

  Future<void> _loadFavCount() async {
    final favs = await ApiService.getFavorites();
    if (mounted) setState(() => _favCount = favs.length);
  }

  Future<void> _pickAndUploadPhoto() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;
      final bytes = await image.readAsBytes();
      
      if (!mounted) return;
      setState(() => _uploadingPhoto = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppTexts.t('uploading'))),
      );
      
      final error = await ApiService.uploadProfilePhoto(
        bytes,
        fileName: image.name.isEmpty ? 'profile.jpg' : image.name,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? AppTexts.t('photoUploaded')),
          backgroundColor: error == null ? null : Colors.red,
        ),
      );
      if (error == null && mounted) {
        setState(() {});
        await ApiService.reloadCurrentUser();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppTexts.t('uploadPhotoError')}: $e')),
      );
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  Future<void> _sendPasswordReset() async {
    final email = ApiService.currentUser?.email;
    if (email == null || email.isEmpty) return;
    final error = await ApiService.sendPasswordReset(email);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? '${AppTexts.t('emailSentReset')}\n${AppTexts.t('passwordResetTip')}')),
    );
  }

  Future<void> _openChangePasswordDialog() async {
    final currentCtrl = TextEditingController();
    final nextCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    var obscureCurrent = true;
    var obscureNext = true;
    var obscureConfirm = true;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return AlertDialog(
              title: Text(AppTexts.t('changePassword')),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: currentCtrl,
                      obscureText: obscureCurrent,
                      decoration: InputDecoration(
                        labelText: AppTexts.t('currentPassword'),
                        suffixIcon: IconButton(
                          icon: Icon(obscureCurrent ? Icons.visibility : Icons.visibility_off),
                          onPressed: () => setLocal(() => obscureCurrent = !obscureCurrent),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nextCtrl,
                      obscureText: obscureNext,
                      decoration: InputDecoration(
                        labelText: AppTexts.t('newPassword'),
                        suffixIcon: IconButton(
                          icon: Icon(obscureNext ? Icons.visibility : Icons.visibility_off),
                          onPressed: () => setLocal(() => obscureNext = !obscureNext),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: confirmCtrl,
                      obscureText: obscureConfirm,
                      decoration: InputDecoration(
                        labelText: AppTexts.t('confirmNewPassword'),
                        suffixIcon: IconButton(
                          icon: Icon(obscureConfirm ? Icons.visibility : Icons.visibility_off),
                          onPressed: () => setLocal(() => obscureConfirm = !obscureConfirm),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(AppTexts.t('cancel')),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(AppTexts.t('save')),
                ),
              ],
            );
          },
        );
      },
    );

    if (ok != true || !mounted) return;

    final current = currentCtrl.text.trim();
    final next = nextCtrl.text.trim();
    final confirm = confirmCtrl.text.trim();
    if (current.isEmpty || next.isEmpty || confirm.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppTexts.t('required'))),
      );
      return;
    }
    if (next.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppTexts.t('passwordMin'))),
      );
      return;
    }
    if (next != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppTexts.t('passwordMismatch'))),
      );
      return;
    }

    final error = await ApiService.changePasswordWithCurrentPassword(
      currentPassword: current,
      newPassword: next,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? AppTexts.t('passwordUpdated')),
        backgroundColor: error == null ? null : Colors.red,
      ),
    );
  }

  Future<void> _sendVerificationEmail() async {
    final error = await ApiService.sendEmailVerification();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Email de verification envoye. Verifiez votre boite mail.')),
    );
  }

  Future<void> _refreshVerificationState() async {
    await ApiService.reloadCurrentUser();
    if (mounted) setState(() {});
  }

  String _memberSince(dynamic createdAt) {
    DateTime? d;
    if (createdAt is DateTime) {
      d = createdAt;
    } else if (createdAt is String) {
      d = DateTime.tryParse(createdAt);
    } else if (createdAt != null) {
      d = DateTime.tryParse(createdAt.toString());
    }
    if (d == null) return 'Date inconnue';
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final yy = d.year.toString();
    return '$dd/$mm/$yy';
  }

  @override
  Widget build(BuildContext context) {
    final user = ApiService.currentUser;
    final name  = user?.displayName ?? (user == null ? AppTexts.t('visitor') : AppTexts.t('user'));
    final email = user?.email ?? '';
    final photo = user?.photoURL;
    final initials = name.isNotEmpty
      ? name.trim().split(' ').map((w) => w[0].toUpperCase()).take(2).join()
      : '?';
    return Scaffold(
      appBar: AppBar(title: Text(AppTexts.t('profile'))),
      body: SingleChildScrollView(child: Column(children: [
        Container(
          width:double.infinity, padding:const EdgeInsets.all(24),
          color:AppTheme.primaryColor.withValues(alpha: 0.08),
          child: Column(children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 45,
                  backgroundColor: AppTheme.primaryColor,
                  backgroundImage: (photo != null && photo.isNotEmpty) ? NetworkImage(photo) : null,
                  child: (photo != null && photo.isNotEmpty)
                      ? null
                      : Text(initials, style: const TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: _uploadingPhoto ? null : _pickAndUploadPhoto,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: _uploadingPhoto
                          ? const Padding(
                              padding: EdgeInsets.all(7),
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height:12),
            Text(name,style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
            Text(email,style:const TextStyle(color:Colors.grey)),
            const SizedBox(height:16),
            StreamBuilder<List<City>>(
              stream: DataService.streamCities(),
              builder: (ctx, citySnap) {
                final cityCount = citySnap.data?.length ?? 0;
                return StreamBuilder<List<Place>>(
                  stream: DataService.streamPlaces(),
                  builder: (ctx, placeSnap) {
                    final placeCount = placeSnap.data?.length ?? 0;
                    return Row(mainAxisAlignment:MainAxisAlignment.center,children:[
                      _stat(AppTexts.t('favorites'),_favCount.toString()),
                      const SizedBox(width:32),
                      _stat(AppTexts.t('citiesLabel'),'$cityCount'),
                      const SizedBox(width:32),
                      _stat(AppTexts.t('placesLabel'),'$placeCount'),
                    ]);
                  },
                );
              },
            ),
            if (user != null) ...[
              const SizedBox(height: 14),
              StreamBuilder(
                stream: ApiService.streamCurrentUserDoc(),
                builder: (ctx, snap) {
                  final data = snap.data?.data() ?? <String, dynamic>{};
                  final role = (data['role'] ?? 'visitor').toString();
                    final since = _memberSince(data['createdAt'] ?? user.createdAt);
                  final verified = user.emailVerified;
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      Chip(
                        avatar: const Icon(Icons.verified_user, size: 16),
                        label: Text('${AppTexts.t('roleLabel')}: $role'),
                      ),
                      Chip(
                        avatar: Icon(verified ? Icons.mark_email_read : Icons.mark_email_unread, size: 16),
                        label: Text(verified ? AppTexts.t('verifiedEmail') : AppTexts.t('unverifiedEmail')),
                      ),
                      Chip(
                        avatar: const Icon(Icons.calendar_month, size: 16),
                        label: Text('${AppTexts.t('memberSince')}: $since'),
                      ),
                    ],
                  );
                },
              ),
              if (!user.emailVerified) ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _sendVerificationEmail,
                      icon: const Icon(Icons.mark_email_unread),
                      label: Text(AppTexts.t('verifyMyEmail')),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _refreshVerificationState,
                      child: Text(AppTexts.t('iVerified')),
                    ),
                  ],
                ),
              ],
            ],
          ]),
        ),
        const SizedBox(height:8),
        if (user == null) ...[
          _tile(context, Icons.login, AppTexts.t('login'), AppTheme.primaryColor, '/login'),
          _tile(context, Icons.person_add_alt_1, AppTexts.t('createAccount'), AppTheme.secondaryColor, '/register'),
        ],
        if (user != null)
          _tile(context,Icons.edit,AppTexts.t('editProfile'),AppTheme.primaryColor,'/edit-profile'),
        if (user != null)
          ListTile(
            onTap: _openChangePasswordDialog,
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.lock_reset, color: Colors.orange),
            ),
            title: Text(AppTexts.t('changePassword')),
            subtitle: Text(AppTexts.t('newPassword')),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ),
        if (user != null)
          ListTile(
            onTap: _sendPasswordReset,
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.email_outlined, color: Colors.blue),
            ),
            title: Text(AppTexts.t('resetPassword')),
            subtitle: Text(AppTexts.t('receiveLink')),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ),
        _tile(context,Icons.settings,AppTexts.t('settings'),Colors.grey,'/settings'),
        if (user != null)
          FutureBuilder<bool>(
            future: ApiService.isAdmin(),
            builder: (ctx, snap) {
              if (snap.data == true) {
                return _tile(context, Icons.admin_panel_settings, AppTexts.t('adminDashboard'), Colors.indigo, '/admin');
              }
              return const SizedBox.shrink();
            },
          ),
        _tile(context,Icons.favorite,AppTexts.t('favorites'),Colors.red,'/favorites'),
        _tile(context,Icons.chat_bubble,'Chatbot Guide',AppTheme.secondaryColor,'/chatbot'),
        _tile(context,Icons.map,AppTexts.t('interactiveMap'),Colors.blue,'/map'),
        _tile(context,Icons.camera_alt,'AR Scanner',Colors.purple,'/ar'),
        const Divider(height:32),
        if (user != null)
          ListTile(
            onTap: () async {
              await ApiService.logout();
              if (context.mounted) context.go('/login');
            },
            leading:Container(width:40,height:40,decoration:BoxDecoration(color:Colors.red.withValues(alpha: 0.1),borderRadius:BorderRadius.circular(10)),child:const Icon(Icons.logout,color:Colors.red)),
            title:Text(AppTexts.t('logout'),style:const TextStyle(color:Colors.red)),
            trailing:const Icon(Icons.arrow_forward_ios,size:14,color:Colors.grey),
          ),
        const SizedBox(height:24),
      ])),
    );
  }

  Widget _stat(String label, String val) =>
    Column(children:[Text(val,style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),Text(label,style:const TextStyle(color:Colors.grey,fontSize:12))]);

  Widget _tile(BuildContext ctx,IconData icon,String label,Color color,String route) =>
    ListTile(onTap:()=>ctx.push(route),leading:Container(width:40,height:40,decoration:BoxDecoration(color:color.withValues(alpha: 0.12),borderRadius:BorderRadius.circular(10)),child:Icon(icon,color:color)),title:Text(label),trailing:const Icon(Icons.arrow_forward_ios,size:14,color:Colors.grey));
}