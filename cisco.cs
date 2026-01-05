using System.Threading;
using System.Windows.Automation;
using System.Windows.Forms;

namespace Cisco
{
    internal class Program
    {
        static void Main(string[] args)
        {
            var polltime = 500;
            var mail = "";
            var pass = "";
            var form = AutomationElement.RootElement.FindFirst(TreeScope.Descendants, new PropertyCondition(AutomationElement.AutomationIdProperty, "PTLogin"));
            var button = form.FindFirst(TreeScope.Descendants, new AndCondition(
                new PropertyCondition(AutomationElement.ClassNameProperty, "QPushButton"),
                new PropertyCondition(AutomationElement.NameProperty, "")
                ));
            (button.GetCurrentPattern(TogglePattern.Pattern) as TogglePattern).Toggle();
            var login = form.FindFirst(TreeScope.Descendants, new PropertyCondition(AutomationElement.ClassNameProperty, "QPushButton"));
            (login.GetCurrentPattern(InvokePattern.Pattern) as InvokePattern).Invoke();

            AutomationElement loginform = null;
            while (loginform is null)
            {
                Thread.Sleep(polltime);
                loginform = form.FindFirst(TreeScope.Descendants, new PropertyCondition(AutomationElement.AutomationIdProperty, "PTLogin.NetAcadLoginForm"));
            }
            AutomationElement mailbox = null;
            while (mailbox is null)
            {
                Thread.Sleep(polltime);
                mailbox = loginform.FindFirst(TreeScope.Descendants, new AndCondition(
                new PropertyCondition(AutomationElement.NameProperty, "Email "), // non-breaking space!!!
                new PropertyCondition(AutomationElement.IsKeyboardFocusableProperty, true)
                ));
            }

            mailbox.SetFocus();
            SendKeys.SendWait($"{mail}~");

            AutomationElement passbox = null;
            while (passbox is null)
            {
                Thread.Sleep(polltime);
                passbox = loginform.FindFirst(TreeScope.Descendants, new AndCondition(
                new PropertyCondition(AutomationElement.NameProperty, "Password "), // non-breaking space!!!
                new PropertyCondition(AutomationElement.IsPasswordProperty, true)
                ));
            }

            passbox.SetFocus();
            Thread.Sleep(polltime);
            SendKeys.SendWait($"{pass}~");
        }
    }
}
