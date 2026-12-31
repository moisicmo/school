import { useQuery } from '@tanstack/react-query'
import { ExternalLink, KeyRound, LogOut } from 'lucide-react'
import { NavLink, useLocation } from 'react-router'
import { useDependencies } from '@/app/dependencies-context'
import { navigation } from '@/app/navigation'
import crest from '@/assets/images/escudo.png'
import {
  Sidebar,
  SidebarContent,
  SidebarFooter,
  SidebarGroup,
  SidebarGroupLabel,
  SidebarHeader,
  SidebarMenu,
  SidebarMenuButton,
  SidebarMenuItem,
  useSidebar,
} from '@/components/ui/sidebar'
import { strings } from '@/core/constants/strings'
import { ChangePasswordDialog } from '@/features/auth/presentation/change-password-dialog'
import { useSession } from '@/features/auth/presentation/session'

export function AppSidebar() {
  const { pathname } = useLocation()
  const { profile, logout } = useSession()
  const { setOpenMobile } = useSidebar()
  const { settings } = useDependencies()
  const link = useQuery({ queryKey: ['externalLink'], queryFn: settings.externalLink })

  return (
    <Sidebar>
      <SidebarHeader className="flex-row items-center gap-3 p-4">
        <img src={crest} alt={strings.app.logoAlt} className="size-11 object-contain" />
        <div className="min-w-0">
          <p className="truncate font-bold text-sidebar-primary">{strings.app.name}</p>
          <p className="truncate text-xs">{strings.app.panel}</p>
        </div>
      </SidebarHeader>
      <SidebarContent>
        {navigation.filter((group) => profile.roles.includes(group.role)).map((group) => (
          <SidebarGroup key={group.label}>
            <SidebarGroupLabel>{group.label}</SidebarGroupLabel>
            <SidebarMenu>
              {group.items.map((item) => (
                <SidebarMenuItem key={item.path}>
                  <SidebarMenuButton asChild isActive={pathname.startsWith(item.path)}>
                    <NavLink to={item.path} onClick={() => setOpenMobile(false)}>
                      <item.icon />
                      <span>{item.label}</span>
                    </NavLink>
                  </SidebarMenuButton>
                </SidebarMenuItem>
              ))}
            </SidebarMenu>
          </SidebarGroup>
        ))}
      </SidebarContent>
      <SidebarFooter>
        <SidebarMenu>
          {link.data && (
            <SidebarMenuItem>
              <SidebarMenuButton asChild>
                <a href={link.data.url} target="_blank" rel="noopener noreferrer">
                  <ExternalLink />
                  <span>{link.data.text}</span>
                </a>
              </SidebarMenuButton>
            </SidebarMenuItem>
          )}
          <SidebarMenuItem>
            <ChangePasswordDialog
              trigger={
                <SidebarMenuButton>
                  <KeyRound />
                  <span>{strings.nav.changePassword}</span>
                </SidebarMenuButton>
              }
            />
          </SidebarMenuItem>
          <SidebarMenuItem>
            <SidebarMenuButton onClick={logout}>
              <LogOut />
              <span>{strings.nav.logout}</span>
            </SidebarMenuButton>
          </SidebarMenuItem>
        </SidebarMenu>
        <p className="truncate px-2 py-1 text-xs">{profile.fullName}</p>
      </SidebarFooter>
    </Sidebar>
  )
}
