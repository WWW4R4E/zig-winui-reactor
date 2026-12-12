#include <windows.h>
#include <cstdio>
#include "winrt/Windows.Foundation.h"
#include "winrt/Microsoft.UI.Xaml.h"
#include "winrt/Microsoft.UI.Xaml.Controls.h"
#include "winrt/Microsoft.UI.Xaml.Markup.h"
#include "winrt/Microsoft.UI.Xaml.XamlTypeInfo.h"
#include "MddBootstrap.h"

#ifndef SWAP_MASK
#if defined(SWAP_ALL)
#define SWAP_MASK 511
#else
#define SWAP_MASK 0
#endif
#endif
#define SWAP_BIT(n) (((SWAP_MASK >> (n)) & 1) != 0)

using namespace winrt;
using namespace winrt::Windows::Foundation;
using namespace winrt::Microsoft::UI::Xaml;
using namespace winrt::Microsoft::UI::Xaml::Controls;

extern "C" int zig_set_button_content(void*);
extern "C" int zig_append_child(void*, void*);
extern "C" int zig_merge_resources();
extern "C" void* zig_create_panel_activation();
extern "C" void* zig_create_panel_composable();
extern "C" void* zig_create_button();
extern "C" void* zig_create_window();
extern "C" int zig_set_content(void*, void*);
extern "C" int zig_activate(void*);
extern "C" int zig_coinitialize_sta();

struct App : ApplicationT<App, winrt::Microsoft::UI::Xaml::Markup::IXamlMetadataProvider>
{
    winrt::Microsoft::UI::Xaml::Markup::IXamlType GetXamlType(winrt::Windows::UI::Xaml::Interop::TypeName const& type)
    { return m_provider.GetXamlType(type); }
    winrt::Microsoft::UI::Xaml::Markup::IXamlType GetXamlType(param::hstring const& fullName)
    { return m_provider.GetXamlType(fullName); }
    winrt::com_array<winrt::Microsoft::UI::Xaml::Markup::XmlnsDefinition> GetXmlnsDefinitions()
    { return m_provider.GetXmlnsDefinitions(); }

    void OnLaunched(LaunchActivatedEventArgs const&)
    {
        fprintf(stderr, "[cpp] OnLaunched\n");
#if defined(SWAP_RESOURCES) || SWAP_BIT(1)
        int rr = zig_merge_resources();
        fprintf(stderr, "[cpp] zig_merge_resources -> %d\n", rr);
#else
        ResourceDictionary rd;
        Application::Current().Resources(rd);
        rd.MergedDictionaries().Append(XamlControlsResources{});
#endif
        fprintf(stderr, "[cpp] resources merged\n");

#if defined(SWAP_WINDOW) || SWAP_BIT(2)
        Window w{ nullptr };
        winrt::attach_abi(w, zig_create_window());
#else
        Window w{};
#endif
#if defined(SWAP_PANEL_ACT) || SWAP_BIT(3)
        StackPanel panel{ nullptr };
        winrt::attach_abi(panel, zig_create_panel_activation());
#elif defined(SWAP_PANEL_COMP)
        StackPanel panel{ nullptr };
        winrt::attach_abi(panel, zig_create_panel_composable());
#else
        StackPanel panel;
#endif
#if defined(SWAP_BUTTON) || SWAP_BIT(4)
        Button button{ nullptr };
        winrt::attach_abi(button, zig_create_button());
#else
        Button button;
#endif
#if defined(SWAP_BTN_CONTENT) || SWAP_BIT(5)
        int br = zig_set_button_content(winrt::get_abi(button));
        fprintf(stderr, "[cpp] zig_set_button_content -> %d\n", br);
#else
        button.Content(box_value(L"Button"));
#endif
#if defined(SWAP_APPEND) || SWAP_BIT(6)
        int ar = zig_append_child(winrt::get_abi(panel), winrt::get_abi(button));
        fprintf(stderr, "[cpp] zig_append_child -> %d\n", ar);
#else
        panel.Children().Append(button);
#endif
#if defined(SWAP_CONTENT) || SWAP_BIT(7)
        int cr = zig_set_content(winrt::get_abi(w), winrt::get_abi(panel));
        fprintf(stderr, "[cpp] zig_set_content -> %d\n", cr);
#else
        w.Content(panel);
#endif
#if defined(SWAP_ACTIVATE) || SWAP_BIT(8)
        int ac = zig_activate(winrt::get_abi(w));
        fprintf(stderr, "[cpp] zig_activate -> %d\n", ac);
#else
        w.Activate();
#endif
        fprintf(stderr, "[cpp] UI ready\n");
    }
};

int WINAPI wWinMain(HINSTANCE, HINSTANCE, PWSTR, int)
{
    fprintf(stderr, "[cpp] wWinMain\n");
    PACKAGE_VERSION minVer{};
    minVer.Major = 2; minVer.Minor = 6; minVer.Build = 5; minVer.Revision = 0;
    HRESULT hr = MddBootstrapInitialize(0x00020000, nullptr, minVer);
    fprintf(stderr, "[cpp] bootstrap hr=0x%08X\n", (unsigned)hr);
    if (FAILED(hr)) return 1;

#if defined(SWAP_APARTMENT) || SWAP_BIT(0)
    int ap = zig_coinitialize_sta();
    fprintf(stderr, "[cpp] zig_coinitialize_sta -> %d\n", ap);
#else
    init_apartment(apartment_type::multi_threaded);
    fprintf(stderr, "[cpp] apartment MTA\n");
#endif
    Application::Start([](auto&&) { make<App>(); });
    fprintf(stderr, "[cpp] Application::Start returned\n");
    return 0;
}
