// 职责：连接界面的 IP 输入与连接按钮（点击后经 DelegeteList.Connect 发起连接）
using UnityEngine;
using UnityEngine.UI;

public class ConnectManage : MonoBehaviour
{

    public InputField inputField;

    public Button connectButton;
    void Start()
    {
        connectButton.onClick.AddListener(() =>
        {
            string ip = inputField.text;
            if (ip==null)
            {
                ip = "220.177.84.25";
            }
            DelegeteList.Instant.Connect?.Invoke(ip);

            this.gameObject.SetActive(false);
        });
    }

    void Update()
    {
        
    }
}
