import { Archive, Database, Download, Files, KeyRound, ShieldAlert } from "lucide-react";
import { Button } from "@/components/ui/button";

export function BackupPanel() {
  return (
    <div className="space-y-8">
      <header>
        <p className="flex items-center gap-2 text-sm text-primary">
          <Archive className="h-4 w-4" /> Sirf owner ke liye
        </p>
        <h2 className="mt-2 font-display text-3xl">Website backup</h2>
        <p className="mt-3 text-sm text-muted-foreground">
          Data is project ke Lovable Cloud mein hai, GitHub repository mein nahin. Poora backup lene
          ke liye neeche ki chaar cheezen alag mehfooz karein.
        </p>
        <Button variant="glass" asChild className="mt-4">
          <a href="/novels-forever-backup-guide.txt" download>
            <Download /> Backup guide download
          </a>
        </Button>
        <p className="mt-2 text-xs text-muted-foreground">
          Yeh sirf guide hai; database export neeche diye gaye Cloud option se shuru hota hai.
        </p>
      </header>

      <section className="border-t border-border pt-6">
        <h3 className="flex items-center gap-2 text-lg font-semibold">
          <Database className="h-5 w-5 text-primary" /> 1. Poora database + login accounts
        </h3>
        <ol className="mt-4 list-decimal space-y-3 pl-5 text-sm">
          <li>
            Lovable mein isi project ko kholen: <strong>More → Database → Manage → Settings</strong>
            .
          </li>
          <li>
            <strong>Export project data → Export data</strong> par click karein.
          </li>
          <li>
            <strong>Database → Export → Start export</strong> karein.
          </li>
          <li>
            Email ke download link se export save karein; Lovable ise{" "}
            <strong>More → Storage</strong> mein bhi save karta hai.
          </li>
        </ol>
        <p className="mt-4 text-sm text-muted-foreground">
          Is export mein poora database, uski structure aur data aata hai: users ke accounts aur
          password hashes, profiles, roles, payments, memberships, reviews, security questions ke
          saved hashes, announcements, catalog aur settings samet. Password hashes asal passwords ka
          readable text nahin hote.
        </p>
        <p className="mt-3 text-sm text-muted-foreground">
          Har 24 ghante mein ek export; file ki limit 500 GiB hai. Project paused ho to pehle resume
          karein.
        </p>
      </section>

      <section className="border-t border-border pt-6">
        <h3 className="flex items-center gap-2 text-lg font-semibold">
          <Files className="h-5 w-5 text-primary" /> 2. Photos, PDFs aur audio
        </h3>
        <p className="mt-3 text-sm text-muted-foreground">
          <strong>More → Storage</strong> se sab buckets ke files download karein, khaas taur par
          novel-pdfs, novel-covers aur announcements. Inhein unke folder aur file names ke saath
          save karein. Database export aur daily backups mein yeh files shamil nahin hote. Google
          Drive aur YouTube par rakha content wahan hi rehta hai; uski apni copy aur access bhi
          mehfooz rakhein.
        </p>
      </section>

      <section className="border-t border-border pt-6">
        <h3 className="flex items-center gap-2 text-lg font-semibold">
          <Archive className="h-5 w-5 text-primary" /> 3. Website ka code
        </h3>
        <p className="mt-3 text-sm text-muted-foreground">
          GitHub mein deploy wali repository se <strong>Code → Download ZIP</strong> karein. Lovable
          wala code bhi chahiye to uski connected repository ki ZIP alag save karein. Repository ki
          copy mein live users, payments aur reviews nahin aate.
        </p>
      </section>

      <section className="border-t border-border pt-6">
        <h3 className="flex items-center gap-2 text-lg font-semibold">
          <KeyRound className="h-5 w-5 text-primary" /> 4. Keys aur service settings
        </h3>
        <p className="mt-3 text-sm text-muted-foreground">
          GetPay credentials apne payment account se secure password manager mein rakhein. Hosting
          ke environment settings, login return addresses aur GetPay webhook address ka record bhi
          rakhein. Secrets aur sign-in provider settings database export mein nahin aate. Kisi key
          ko public repository mein na daalein.
        </p>
      </section>

      <section className="border-t border-border pt-6">
        <h3 className="text-lg font-semibold">Doosri repository par safely shift</h3>
        <p className="mt-3 text-sm text-muted-foreground">
          Sirf repository ya Vercel deployment badal rahe hain to nayi website ko{" "}
          <strong>isi Lovable Cloud</strong> se connect rakhein; data import ki zaroorat nahin.
          GetPay secrets nayi hosting mein set karein, naye address ke login returns aur webhook
          update karein, aur sign-in, reviews aur payment confirmation check karein.
        </p>
        <p className="mt-3 text-sm text-muted-foreground">
          Database bhi alag chahiye to export ko apne alag database project mein restore karwayein,
          storage files same paths par upload karein aur keys / login settings dobara configure
          karein. Password hashes export mein hain, is liye sahi auth restore ke baad users apne
          passwords rakh sakte hain. Nayi site par sab verify hone tak purani website aur database
          ko delete na karein; transfer ke dauran naye sign-ups, reviews aur payments rok kar final
          export lein taake naya data miss na ho.
        </p>
      </section>

      <aside className="border-t border-border pt-6 text-sm">
        <h3 className="flex items-center gap-2 font-semibold">
          <ShieldAlert className="h-5 w-5 text-destructive" /> Restore se pehle
        </h3>
        <p className="mt-3 text-muted-foreground">
          Cloud roz ek automatic database backup rakhta hai, taqreeban 14 din tak. Apne available
          timestamps <strong>More → Database → Manage → Backups</strong> mein dekhein. Sirf daily
          snapshots restore hote hain, kisi bhi exact waqt ka restore nahin. Restore isi project ka
          database badalta hai: snapshot ke baad ka data permanently kho jata hai, schema bhi purana
          ho jata hai aur website ka code us se mismatch kar sakta hai. Database kuch minutes
          unavailable ho sakta hai. Pehle current export lein, phir restore ke baad website test
          karein.
        </p>
        <p className="mt-3 text-muted-foreground">
          Backup files mein private member data hota hai; encrypted jagah par rakhein aur public
          link par upload na karein.
        </p>
      </aside>
    </div>
  );
}
