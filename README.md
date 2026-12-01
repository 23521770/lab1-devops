\# NT548 – Lab 1: AWS Infrastructure with Terraform



\## 1. Giới thiệu



Triển khai hạ tầng mạng trên AWS bằng Terraform theo mô hình Infrastructure as Code (IaC), sử dụng kiến trúc module nhằm tăng khả năng tái sử dụng, quản lý và bảo trì.



\## 2. Kiến trúc hệ thống



| Thành phần | Cấu hình |

|---|---|

| Region | ap-southeast-2 (Sydney) |

| Availability Zone | ap-southeast-2a |

| VPC | 10.0.0.0/16 |

| Public Subnet | 10.0.1.0/24 |

| Private Subnet | 10.0.2.0/24 |

| Internet Gateway | 01 |

| NAT Gateway | 01 |

| EC2 Public | t3.micro |

| EC2 Private | t3.micro |

| Operating System | Amazon Linux 2023 |

| Security Group | Public SG, Private SG, Default SG |



Public EC2 truy cập Internet thông qua Internet Gateway. Private EC2 truy cập Internet thông qua NAT Gateway và chỉ cho phép SSH từ Public Security Group.



\## 3. Cấu trúc thư mục



```text

lab1-devops/

├── main.tf

├── variables.tf

├── README.md

├── .gitignore

└── modules/

&#x20;   ├── vpc/

&#x20;   ├── subnet/

&#x20;   ├── internet-gateway/

&#x20;   ├── nat-gateway/

&#x20;   ├── route-table/

&#x20;   ├── security-group/

&#x20;   └── ec2/

```



\## 4. Yêu cầu môi trường



\- Terraform

\- AWS CLI

\- Git

\- OpenSSH Client

\- Tài khoản AWS có quyền quản lý các tài nguyên EC2 và VPC

\- EC2 Key Pair



Kiểm tra phiên bản:



```powershell

terraform -version

aws --version

git --version

ssh -V

```



\## 5. Hướng dẫn triển khai



\### Bước 1: Clone repository



```powershell

git clone https://github.com/23521770/lab1-devops.git

cd lab1-devops

```



\### Bước 2: Cấu hình AWS CLI



```powershell

aws configure --profile nt548-aws

```



Nhập thông tin xác thực AWS hợp lệ và cấu hình:



```text

Default region name: ap-southeast-2

Default output format: json

```



Thiết lập biến môi trường:



```powershell

$env:AWS\_PROFILE = "nt548-aws"

$env:AWS\_REGION = "ap-southeast-2"

$env:AWS\_DEFAULT\_REGION = "ap-southeast-2"

```



Kiểm tra tài khoản AWS:



```powershell

aws sts get-caller-identity

```



\### Bước 3: Cấu hình Key Pair



Sử dụng Key Pair đã tồn tại trong Region Sydney hoặc tạo Key Pair mới trên AWS Console.



Lưu file PEM tại vị trí an toàn trên máy tính cá nhân.



\### Bước 4: Thiết lập biến Terraform



```powershell

$env:TF\_VAR\_ami\_id = "ami-07300d93018670078"

$env:TF\_VAR\_instance\_type = "t3.micro"

$env:TF\_VAR\_key\_name = "nt548-lab1-key"

```



Xác định địa chỉ Public IP:



```powershell

$publicIP = (Invoke-RestMethod "https://checkip.amazonaws.com").Trim()

$env:TF\_VAR\_allowed\_ssh\_cidr = "$publicIP/32"

```



Kiểm tra AMI ID và Key Pair còn hợp lệ trong Region triển khai.



\### Bước 5: Khởi tạo Terraform



```powershell

terraform init

```



Tải provider và khởi tạo các module Terraform.



\### Bước 6: Kiểm tra cấu hình



```powershell

terraform fmt -recursive -check

terraform validate

```



Kiểm tra định dạng và tính hợp lệ của mã nguồn Terraform.



\### Bước 7: Lập kế hoạch triển khai



```powershell

terraform plan "-out=deploy.tfplan"

```



Kiểm tra các tài nguyên dự kiến được tạo.



\### Bước 8: Triển khai hạ tầng



\*\*Cảnh báo:\*\* EC2, EBS, NAT Gateway và Public IPv4 có thể phát sinh chi phí AWS.



Chỉ thực hiện sau khi kiểm tra kế hoạch triển khai:



```powershell

terraform apply "deploy.tfplan"

```



Kiểm tra danh sách tài nguyên:



```powershell

terraform state list

```



\## 6. Kiểm thử hệ thống



\### 6.1. Kiểm tra EC2



```powershell

aws ec2 describe-instances `

&#x20;   --filters "Name=tag:Name,Values=nt548-public-ec2,nt548-private-ec2" `

&#x20;   --query "Reservations\[].Instances\[].{ID:InstanceId,PublicIP:PublicIpAddress,PrivateIP:PrivateIpAddress,State:State.Name}" `

&#x20;   --output table

```



\### 6.2. SSH từ máy tính cá nhân đến Public EC2



```powershell

ssh -i "$HOME\\Downloads\\nt548-lab1-key.pem" ec2-user@PUBLIC\_IP

```



Thay PUBLIC\_IP bằng địa chỉ IP thực tế của Public EC2.



\### 6.3. SSH đến Private EC2 thông qua Public EC2



Thực hiện trên PowerShell:



```powershell

ssh -4 -i "$HOME\\Downloads\\nt548-lab1-key.pem" -o "ProxyCommand=ssh -4 -i $HOME\\Downloads\\nt548-lab1-key.pem -W %h:%p ec2-user@PUBLIC\_IP" ec2-user@PRIVATE\_IP

```



Thay PUBLIC\_IP và PRIVATE\_IP bằng địa chỉ IP thực tế.



Phương pháp này không yêu cầu sao chép khóa bí mật lên Public EC2.



\### 6.4. Kiểm tra kết nối Internet



Thực hiện trên Public EC2 và Private EC2:



```bash

curl -I --max-time 15 https://www.google.com

```



Kiểm tra địa chỉ IP truy cập Internet:



```bash

curl --max-time 15 https://checkip.amazonaws.com

```



Địa chỉ IP trả về trên Private EC2 phải trùng với Elastic IP của NAT Gateway.



\### 6.5. Danh sách Test Case



| ID | Nội dung kiểm thử | Kết quả mong đợi |

|---|---|---|

| TC01 | VPC | Đúng CIDR |

| TC02 | Public Subnet | Đúng VPC và CIDR |

| TC03 | Private Subnet | Đúng VPC và CIDR |

| TC04 | Internet Gateway | Gắn đúng VPC |

| TC05 | Public Route Table | Default route đến IGW |

| TC06 | Private Route Table | Default route đến NAT |

| TC07 | NAT Gateway | Available, thuộc Public Subnet |

| TC08 | Public EC2 | Có Public IP |

| TC09 | Private EC2 | Không có Public IP |

| TC10 | Public Security Group | SSH từ IP được chỉ định |

| TC11 | Private Security Group | SSH từ Public Security Group |

| TC12 | SSH Public đến Private EC2 | Thành công |

| TC13 | SSH từ máy cá nhân đến Public EC2 | Thành công |

| TC14 | Public EC2 truy cập Internet | Thành công qua IGW |

| TC15 | Private EC2 truy cập Internet | Thành công qua NAT |

| TC16 | Kết nối trực tiếp Private EC2 từ Internet | Không thành công |

| TC17 | Default Security Group | Tồn tại và thuộc đúng VPC |



\## 7. Xử lý sự cố SSH



Nếu kết nối SSH báo lỗi Connection timed out:



\- Kiểm tra Public IP của EC2.

\- Kiểm tra Internet Gateway và Route Table.

\- Kiểm tra Security Group có cho phép TCP port 22.

\- Kiểm tra địa chỉ IP nguồn thực tế của kết nối SSH.

\- Có thể sử dụng VPC Flow Logs và CloudWatch Logs để phân tích lưu lượng bị từ chối.



Địa chỉ IP nguồn của HTTPS và SSH có thể khác nhau do cơ chế NAT hoặc CGNAT của nhà cung cấp mạng.



Lưu ý: CloudWatch Logs có thể phát sinh chi phí.



\## 8. Dọn dẹp tài nguyên



Sau khi hoàn thành kiểm thử, lập kế hoạch xóa tài nguyên:



```powershell

terraform plan -destroy "-out=destroy.tfplan"

```



Kiểm tra kế hoạch:



```powershell

terraform show "destroy.tfplan"

```



Xác nhận đúng tài khoản AWS và phạm vi tài nguyên của Lab trước khi thực hiện:



```powershell

terraform apply "destroy.tfplan"

```



Kiểm tra Terraform State:



```powershell

terraform state list

```



Kiểm tra thêm EC2, NAT Gateway, Elastic IP, EBS Volume và CloudWatch Logs để tránh phát sinh chi phí ngoài ý muốn.



\## 9. Bảo mật



Không đưa các thông tin sau lên GitHub:



\- AWS Access Key và Secret Access Key.

\- File khóa bí mật PEM.

\- Terraform State.

\- Terraform Plan.

\- File chứa thông tin xác thực.



Không mở SSH cho toàn bộ Internet (0.0.0.0/0).



\## 10. Công nghệ sử dụng



\- Amazon Web Services (AWS)

\- HashiCorp Terraform

\- AWS CLI

\- Amazon Linux 2023

\- Git và GitHub

