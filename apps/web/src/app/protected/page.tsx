import { redirect } from 'next/navigation'

// Redirect to dashboard - this page is now just a compatibility route
export default function ProtectedPage() {
  redirect('/dashboard')
}
