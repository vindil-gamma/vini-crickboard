# VINI CRICKBOARD

A browser-based cricket scorer for live matches, scorecards, teams, player rankings, and series.

## Supabase setup

The site uses Supabase email/password authentication and keeps one private data record per account. The browser uses only the Supabase project URL and publishable key; row-level security prevents accounts from reading or changing another user's record.

1. In the Supabase dashboard, open **SQL Editor**, paste in [`supabase-schema.sql`](supabase-schema.sql), and run it. If you already ran an earlier version, run the updated SQL again to add public scorecard sharing.
2. Under **Authentication → URL Configuration**, set the Site URL to `https://vindil-gamma.github.io/vini-crickboard/` and add that same URL to the redirect URLs.
3. Ensure email/password sign-in is enabled under **Authentication → Sign In / Providers**.
4. Open the published site and create an account. If this browser already has saved matches, the app asks whether to import them into the new account.
5. To share a completed match, sign in, choose **SHARE SCORECARD**, and send the copied link. Anyone with the link can see that match's result and scorecards without signing in. Use **REVOKE PUBLIC LINK** to disable access; deleting a match also revokes its link.

### Optional Google sign-in

Google sign-in requires OAuth credentials in both Google Cloud and Supabase:

1. In Google Cloud Console, configure the OAuth consent screen and create an OAuth client ID with application type **Web application**.
2. Add this authorized redirect URI to the Google OAuth client: `https://ldawpfzjmnvdzeliikfk.supabase.co/auth/v1/callback`
3. In Supabase, open **Authentication → Sign In / Providers → Google**, enable the provider, and enter the Google client ID and client secret.
4. In Supabase **Authentication → URL Configuration**, add `https://vindil-gamma.github.io/vini-crickboard/` to the allowed redirect URLs.
5. Save the settings and use **Continue with Google** on the website's sign-in page.

Keep the Google client secret in Supabase only; never put it in this repository.

Supabase's built-in email service has strict sending limits. If signup confirmation emails hit the rate limit, either configure custom SMTP in the Supabase Auth settings, or disable **Confirm email** in **Authentication → Sign In / Providers → Email** for a personal deployment. Disabling confirmation skips email verification for new accounts. Wait for the active rate limit to reset before retrying signup.

## Match controls

- Completed matches are **private by default**. Use **MAKE PUBLIC** for an individual scorecard and **COPY PUBLIC LINK** to share it. **MAKE PRIVATE** revokes its public link.
- Starting an unfinished match with the same teams and format offers to resume the existing match instead. Starting a rematch after a completed match requires confirmation.
- At the end of an over, the previous bowler is excluded from the next-bowler choices. At the end of an innings, the next-innings dialog explains the completed score and asks for new opening batters and a bowler.
- Sign in with email and password; use **CREATE AN ACCOUNT** for a new account or **FORGOT PASSWORD?** to reset one.

The Supabase URL and publishable key are configured in `index.html`; publishable keys are intended for client-side use. Never put a database password, service-role key, or other secret in this repository. Do not remove or weaken the row-level security policies in the SQL setup.

Without signing in, match data stays in the current browser. Signed-in data syncs to the user's private Supabase account when changes are saved. Sharing is opt-in and publishes only the selected completed match; all unshared data remains private.
