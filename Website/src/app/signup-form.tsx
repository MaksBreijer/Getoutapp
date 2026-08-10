"use client";

import { FormEvent, useState } from "react";

export function SignupForm() {
  const [joined, setJoined] = useState(false);

  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setJoined(true);
  }

  if (joined) {
    return (
      <div className="signup-success" role="status">
        <span>✓</span>
        <div><strong>You&apos;re in.</strong><small>Welcome to the No Snooze Club.</small></div>
      </div>
    );
  }

  return (
    <form className="signup-form" onSubmit={submit}>
      <label className="sr-only" htmlFor="email">Email address</label>
      <input id="email" type="email" placeholder="YOUR EMAIL ADDRESS" required />
      <button type="submit">JOIN THE CLUB <span aria-hidden="true">↗</span></button>
    </form>
  );
}
