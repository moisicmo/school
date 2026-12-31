import { Link } from 'react-router'
import { routes } from '@/app/routes'
import { strings } from '@/core/constants/strings'

export function LegalLinks() {
  return (
    <nav className="flex flex-wrap justify-center gap-4 underline">
      <Link to={routes.privacy}>{strings.legal.privacy}</Link>
      <Link to={routes.deleteAccount}>{strings.legal.deleteAccount}</Link>
    </nav>
  )
}
