export default function Home() {
  return (
    <main className="flex flex-1 flex-col border-t-4 border-accent">
      <div className="flex flex-1 flex-col items-center justify-center gap-2 p-8 text-center">
        <p className="text-xs font-semibold tracking-widest text-accent-text uppercase">
          Platform Admin
        </p>
        <h1 className="font-display text-3xl font-bold tracking-tight text-primary">
          GAARSI Super Admin Dashboard
        </h1>
        <p className="text-foreground">Smart Deliveries. Real-Time Tracking.</p>
        <p className="text-sm text-muted-foreground">
          Foundation only. Platform administration features come in later tasks.
        </p>
      </div>
    </main>
  );
}
