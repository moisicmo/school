import { SectionCard } from '@/components/shared/section-card'
import { strings } from '@/core/constants/strings'
import { ContactEmail } from './contact-email'
import { LegalLayout } from './legal-layout'

const text = strings.legal

export function PrivacyPage() {
  return (
    <LegalLayout title={text.privacy} description={text.updated}>
      <p>{text.intro}</p>
      {text.sections.map((section) => (
        <SectionCard key={section.title} title={section.title}>
          <ul className="list-disc space-y-2 pl-5">
            {section.items.map((item) => (
              <li key={item}>{item}</li>
            ))}
          </ul>
        </SectionCard>
      ))}
      <SectionCard title={text.contactTitle}>
        <p>
          {text.contact} <ContactEmail />
        </p>
      </SectionCard>
    </LegalLayout>
  )
}
