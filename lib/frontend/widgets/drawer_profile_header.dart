import 'package:flutter/material.dart';

import '../../backend/auth/app_user.dart';

class DrawerProfileHeader extends StatelessWidget {
  const DrawerProfileHeader({required this.user, super.key});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 2, 14, 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          child: Text(user.initials,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.friendlyName, maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(user.identityLabel, maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            Row(children: [
              Icon(user.emailVerified ? Icons.verified_rounded : Icons.info_outline,
                size: 14, color: user.emailVerified ? colors.primary : colors.error),
              const SizedBox(width: 4),
              Text(user.emailVerified ? 'Verified account' : 'Email not verified',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: user.emailVerified ? colors.primary : colors.error,
                )),
            ]),
          ],
        )),
      ]),
    );
  }
}
