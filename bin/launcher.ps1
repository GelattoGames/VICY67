# VICY67 Launcher (fork do StivenLVDK) - escolhe console, gerador de quadros, multiplicador e preset, e abre o jogo.
# Aberto por "VICY67 Launcher.exe". Escreve so: data\7952987A\settings.ini (frame_generator e
# frame_generation), bin\sm86\dlssg_sm86.ini (Preset) e bin\launcher.json (ultimas escolhas).
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
$ErrorActionPreference = 'Stop'
$bin  = $PSScriptRoot
$here = Split-Path -Parent $bin
$settingsIni = Join-Path $here 'data\7952987A\settings.ini'
$sm86Ini     = Join-Path $bin 'sm86\dlssg_sm86.ini'
$stateFile   = Join-Path $bin 'launcher.json'
$appVersion  = '1.3'   # versao deste pacote: suba a cada Release (tag vX.Y no GitHub)
$releasesUrl = 'https://github.com/GelattoGames/VICY67/releases/latest'
$discordUrl = 'https://github.com/GelattoGames/VICY67/issues'   # VICY67: ajuda pelas Issues do GitHub (troque pelo convite do Discord da GelattoGames)

$state = @{ console = 'S'; mode = 'dlss'; mult = '4x'; preset = 'A' }
if (Test-Path $stateFile) {
    try { (Get-Content $stateFile -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $state[$_.Name] = $_.Value } } catch {}
}

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="VICY67" Width="1120" Height="860" WindowStartupLocation="CenterScreen"
        WindowStyle="None" ResizeMode="CanMinimize" Background="#0A0710" BorderBrush="#2C1E3A" BorderThickness="1"
        FontFamily="Segoe UI" Foreground="#F7F2FA">
  <!-- ETAPA 40: visual no estilo do launcher do VODKA (trilho lateral, cabecalho de pagina, cartoes planos,
       barra de acao embaixo), nas cores do VICY67. As opcoes e as recomendacoes sao as mesmas de antes. -->
  <Window.Resources>
    <SolidColorBrush x:Key="Pink" Color="#FF2BA8"/>
    <SolidColorBrush x:Key="PinkSoft" Color="#FF8FD6"/>
    <SolidColorBrush x:Key="Bg" Color="#0A0710"/>
    <SolidColorBrush x:Key="Elev" Color="#120C19"/>
    <SolidColorBrush x:Key="Card" Color="#17101F"/>
    <SolidColorBrush x:Key="Line" Color="#2C1E3A"/>
    <SolidColorBrush x:Key="Muted" Color="#B3A6C2"/>
    <SolidColorBrush x:Key="Subtle" Color="#85779A"/>
    <!-- VICY67: cores do logo (magenta e por do sol) -->
    <LinearGradientBrush x:Key="Sunset" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF2BA8" Offset="0"/><GradientStop Color="#FF7A2F" Offset="1"/></LinearGradientBrush>
    <LinearGradientBrush x:Key="SunsetHot" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF4FBA" Offset="0"/><GradientStop Color="#FF9A4A" Offset="1"/></LinearGradientBrush>
    <LinearGradientBrush x:Key="SunsetV" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FF2BA8" Offset="0"/><GradientStop Color="#FF7A2F" Offset="1"/></LinearGradientBrush>
    <LinearGradientBrush x:Key="Chrome" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FFFFFF" Offset="0"/><GradientStop Color="#F2E6F5" Offset="0.45"/><GradientStop Color="#FF8FD6" Offset="1"/></LinearGradientBrush>
    <LinearGradientBrush x:Key="SelBg" StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#2E0F2C" Offset="0"/><GradientStop Color="#24101C" Offset="1"/></LinearGradientBrush>

    <Style x:Key="CardOption" TargetType="RadioButton">
      <Setter Property="Foreground" Value="#F7F2FA"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Margin" Value="0,0,10,10"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Border x:Name="b" Background="#1A1222" BorderBrush="{StaticResource Line}" BorderThickness="1.5" CornerRadius="10" Padding="14,11">
              <ContentPresenter/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="#6E2266"/></Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="b" Property="BorderBrush" Value="{StaticResource Sunset}"/>
                <Setter TargetName="b" Property="Background" Value="{StaticResource SelBg}"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False"><Setter TargetName="b" Property="Opacity" Value="0.35"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="Pill" TargetType="RadioButton" BasedOn="{StaticResource CardOption}">
      <Setter Property="Margin" Value="0,0,8,0"/>
      <Setter Property="MinWidth" Value="56"/>
      <Setter Property="HorizontalContentAlignment" Value="Center"/>
    </Style>

    <!-- ETAPA 104: chave Ligada / Desligada da geracao de quadros -->
    <Style x:Key="Switch" TargetType="RadioButton">
      <Setter Property="Foreground" Value="#B3A6C2"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Border x:Name="b" Background="Transparent" CornerRadius="5" Padding="12,4">
              <ContentPresenter/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter Property="Foreground" Value="#F7F2FA"/></Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="b" Property="Background" Value="{StaticResource Sunset}"/>
                <Setter Property="Foreground" Value="#FFFFFF"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- item do trilho lateral -->
    <Style x:Key="Nav" TargetType="RadioButton">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Foreground" Value="#B3A6C2"/>
      <Setter Property="Margin" Value="0,0,0,4"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Grid>
              <Border x:Name="b" Background="Transparent" CornerRadius="6" Padding="14,9">
                <ContentPresenter/>
              </Border>
              <Border x:Name="bar" Width="3" HorizontalAlignment="Left" Margin="0,7" CornerRadius="2" Background="{StaticResource SunsetV}" Visibility="Hidden"/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#1A1222"/></Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="b" Property="Background">
                  <Setter.Value><LinearGradientBrush StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#50FF2BA8" Offset="0"/><GradientStop Color="#00FF2BA8" Offset="1"/></LinearGradientBrush></Setter.Value>
                </Setter>
                <Setter TargetName="bar" Property="Visibility" Value="Visible"/>
                <Setter Property="Foreground" Value="#F7F2FA"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="Section" TargetType="TextBlock">
      <Setter Property="Foreground" Value="{StaticResource Subtle}"/>
      <Setter Property="FontSize" Value="11"/>
      <Setter Property="FontWeight" Value="Bold"/>
      <Setter Property="Margin" Value="0,2,0,10"/>
    </Style>
    <Style x:Key="Title" TargetType="TextBlock">
      <Setter Property="FontSize" Value="15"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
    </Style>
    <Style x:Key="Hint" TargetType="TextBlock">
      <Setter Property="Foreground" Value="{StaticResource Muted}"/>
      <Setter Property="FontSize" Value="12.5"/>
      <Setter Property="TextWrapping" Value="Wrap"/>
      <Setter Property="Margin" Value="0,3,0,0"/>
    </Style>
    <Style x:Key="Panel" TargetType="Border">
      <Setter Property="Background" Value="#E0120C19"/>
      <Setter Property="BorderBrush" Value="{StaticResource Line}"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="CornerRadius" Value="12"/>
      <Setter Property="Padding" Value="18,16,8,8"/>
      <Setter Property="Margin" Value="0,0,0,14"/>
    </Style>
    <Style x:Key="Badge" TargetType="Border">
      <Setter Property="Background" Value="{StaticResource Sunset}"/>
      <Setter Property="CornerRadius" Value="5"/>
      <Setter Property="Padding" Value="6,1"/>
      <Setter Property="VerticalAlignment" Value="Center"/>
    </Style>

    <!-- ETAPA 72: barrinha rosa de rolagem (Jogar e Correcoes realizadas); a rodinha do mouse continua rolando -->
    <Style x:Key="PinkBar" TargetType="ScrollBar">
      <Setter Property="Width" Value="6"/>
      <Setter Property="MinWidth" Value="6"/>
      <Setter Property="Margin" Value="0,6,6,8"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ScrollBar">
            <Border Background="#33FF2BA8" CornerRadius="3">
              <Track x:Name="PART_Track" IsDirectionReversed="True">
                <Track.Thumb>
                  <Thumb>
                    <Thumb.Template>
                      <ControlTemplate TargetType="Thumb">
                        <Border x:Name="T" Background="#FF2BA8" CornerRadius="3" MinHeight="40"/>
                        <ControlTemplate.Triggers>
                          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="T" Property="Background" Value="#FF8FD6"/></Trigger>
                          <Trigger Property="IsDragging" Value="True"><Setter TargetName="T" Property="Background" Value="#FF8FD6"/></Trigger>
                        </ControlTemplate.Triggers>
                      </ControlTemplate>
                    </Thumb.Template>
                  </Thumb>
                </Track.Thumb>
              </Track>
            </Border>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="Btn" TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Foreground" Value="#F7F2FA"/>
      <Setter Property="FontSize" Value="13"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="#1A1222" BorderBrush="{StaticResource Line}" BorderThickness="1.5" CornerRadius="10" Padding="14,9">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="{StaticResource Sunset}"/><Setter TargetName="b" Property="Background" Value="#22142A"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="WinBtn" TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Foreground" Value="#B3A6C2"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="Transparent" Width="46" Height="34">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#2A1530"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>

  <Grid>
    <Grid.RowDefinitions>
      <RowDefinition Height="*"/>
      <RowDefinition Height="Auto"/>
    </Grid.RowDefinitions>
    <Grid.ColumnDefinitions>
      <ColumnDefinition Width="250"/>
      <ColumnDefinition Width="*"/>
    </Grid.ColumnDefinitions>

    <!-- VICY67: brilho de por do sol no fundo, como no logo -->
    <Border Grid.Column="1" Grid.RowSpan="2" IsHitTestVisible="False">
      <Border.Background>
        <RadialGradientBrush Center="0.92,0.02" GradientOrigin="0.92,0.02" RadiusX="0.75" RadiusY="0.6">
          <GradientStop Color="#55FF2BA8" Offset="0"/><GradientStop Color="#22FF7A2F" Offset="0.4"/><GradientStop Color="#00FF2BA8" Offset="1"/>
        </RadialGradientBrush>
      </Border.Background>
    </Border>
    <Border Grid.Column="1" Grid.RowSpan="2" IsHitTestVisible="False">
      <Border.Background>
        <RadialGradientBrush Center="0.05,1" GradientOrigin="0.05,1" RadiusX="0.6" RadiusY="0.45">
          <GradientStop Color="#337A1FA2" Offset="0"/><GradientStop Color="#007A1FA2" Offset="1"/>
        </RadialGradientBrush>
      </Border.Background>
    </Border>

    <!-- trilho lateral -->
    <Border x:Name="Rail" Grid.Row="0" Grid.Column="0" BorderThickness="0,0,1,0">
      <Border.Background><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#1E0B24" Offset="0"/><GradientStop Color="#120A18" Offset="0.45"/><GradientStop Color="#0C0812" Offset="1"/></LinearGradientBrush></Border.Background>
      <Border.BorderBrush><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#99FF2BA8" Offset="0"/><GradientStop Color="#33FF7A2F" Offset="0.5"/><GradientStop Color="#2C1E3A" Offset="1"/></LinearGradientBrush></Border.BorderBrush>
      <Grid Margin="16,18,16,16">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
        <StackPanel Grid.Row="0" Margin="0,-6,0,18">
          <Image x:Name="LogoImg" Height="206" HorizontalAlignment="Center" RenderOptions.BitmapScalingMode="HighQuality">
            <Image.Effect><DropShadowEffect Color="#FF2BA8" BlurRadius="28" ShadowDepth="0" Opacity="0.55"/></Image.Effect>
          </Image>
          <TextBlock Text="LAUNCHER  ·  NVIDIA RTX  ·  AMD EM TESTE" Foreground="{StaticResource Subtle}" FontSize="9.5" FontWeight="Bold" HorizontalAlignment="Center" Margin="0,8,0,0"/>
        </StackPanel>
        <StackPanel Grid.Row="1">
          <RadioButton x:Name="NavPlay" GroupName="nav" Style="{StaticResource Nav}" IsChecked="True">
            <StackPanel Orientation="Horizontal"><TextBlock Text="&#x25B6;" FontSize="11" Margin="0,2,12,0" Foreground="#FF2BA8"/><TextBlock Text="Jogar" FontSize="14" FontWeight="SemiBold"/></StackPanel>
          </RadioButton>
          <RadioButton x:Name="NavGraphics" GroupName="nav" Style="{StaticResource Nav}">
            <StackPanel Orientation="Horizontal"><TextBlock Text="&#x2699;" FontSize="13" Margin="0,0,11,0" Foreground="#FF8FD6"/><TextBlock Text="Gráficos Avançados" FontSize="14" FontWeight="SemiBold"/></StackPanel>
          </RadioButton>
          <RadioButton x:Name="NavFixes" GroupName="nav" Style="{StaticResource Nav}">
            <StackPanel Orientation="Horizontal"><TextBlock Text="&#x2714;" FontSize="12" Margin="0,1,11,0" Foreground="#FF8FD6"/><TextBlock Text="Correções realizadas" FontSize="14" FontWeight="SemiBold"/></StackPanel>
          </RadioButton>
          <RadioButton x:Name="NavAbout" GroupName="nav" Style="{StaticResource Nav}">
            <StackPanel Orientation="Horizontal"><TextBlock Text="&#x2139;" FontSize="13" Margin="0,0,12,0" Foreground="#FF8FD6"/><TextBlock Text="Sobre e créditos" FontSize="14" FontWeight="SemiBold"/></StackPanel>
          </RadioButton>
          <RadioButton x:Name="NavGuide" GroupName="nav" Style="{StaticResource Nav}">
            <StackPanel Orientation="Horizontal"><TextBlock Text="&#x2691;" FontSize="13" Margin="0,0,11,0" Foreground="#FF8FD6"/><TextBlock Text="Orientações" FontSize="14" FontWeight="SemiBold"/></StackPanel>
          </RadioButton>
<!-- >>> SO-NO-ZIP -->
          <RadioButton x:Name="NavSupport" GroupName="nav" Style="{StaticResource Nav}" Visibility="Collapsed">
            <StackPanel Orientation="Horizontal"><TextBlock Text="&#x2665;" FontSize="13" Margin="0,0,11,0" Foreground="#FF2BA8"/><TextBlock Text="Apoie meu projeto" FontSize="14" FontWeight="SemiBold"/></StackPanel>
          </RadioButton>
<!-- <<< SO-NO-ZIP -->
        </StackPanel>
        <StackPanel Grid.Row="2">
          <Button x:Name="UpdateBox" Cursor="Hand" Visibility="Collapsed" Margin="0,0,0,10">
            <Button.Template>
              <ControlTemplate TargetType="Button">
                <Border x:Name="b" Background="#2A0F2A" BorderBrush="#FF2BA8" BorderThickness="1" CornerRadius="8" Padding="12,8">
                  <StackPanel>
                    <TextBlock Text="{TemplateBinding Tag}" Foreground="#FF8FD6" FontWeight="Bold" FontSize="12.5" TextWrapping="Wrap"/>
                    <TextBlock Text="Clique para atualizar agora" Foreground="#B3A6C2" FontSize="11"/>
                  </StackPanel>
                </Border>
                <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#3D1240"/></Trigger></ControlTemplate.Triggers>
              </ControlTemplate>
            </Button.Template>
          </Button>
          <!-- ETAPA 98: servidor do Discord -->
          <Button x:Name="BtnServer" Cursor="Hand" Margin="0,0,0,10">
            <Button.Template>
              <ControlTemplate TargetType="Button">
                <Border x:Name="b" Background="#24140F" BorderBrush="#FF7A2F" BorderThickness="1" CornerRadius="8" Padding="12,8">
                  <StackPanel>
                    <TextBlock Text="Ajuda no GitHub" Foreground="#FFB37A" FontWeight="Bold" FontSize="12.5"/>
                    <TextBlock Text="Issues, novidades e downloads" Foreground="#B3A6C2" FontSize="11"/>
                  </StackPanel>
                </Border>
                <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#3A1F12"/></Trigger></ControlTemplate.Triggers>
              </ControlTemplate>
            </Button.Template>
          </Button>
          <Border Background="#1A1222" BorderBrush="{StaticResource Line}" BorderThickness="1" CornerRadius="8" Padding="12,9">
            <TextBlock FontSize="12" Foreground="{StaticResource Muted}"><Run Text="VICY67" Foreground="#FF8FD6" FontWeight="Bold"/><Run x:Name="VerRun" Text="" Foreground="#FF8FD6" FontWeight="Bold"/><LineBreak/><Run Text="GelattoGames · Silveira Software" Foreground="#85779A" FontSize="11"/></TextBlock>
          </Border>
        </StackPanel>
      </Grid>
    </Border>

    <!-- area principal -->
    <Grid Grid.Row="0" Grid.Column="1">
      <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>

      <!-- barra de titulo (arrastar, minimizar, fechar) -->
      <Grid x:Name="TitleBar" Grid.Row="0" Background="Transparent" Height="34">
        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
          <Button x:Name="BtnMin" Style="{StaticResource WinBtn}"><TextBlock Text="&#x2014;" FontSize="12"/></Button>
          <Button x:Name="BtnClose" Style="{StaticResource WinBtn}"><TextBlock Text="&#x2715;" FontSize="12"/></Button>
        </StackPanel>
      </Grid>

      <!-- pagina Jogar -->
      <ScrollViewer x:Name="PagePlay" Grid.Row="1" VerticalScrollBarVisibility="Auto" Padding="34,0,12,10">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock Text="Jogar" FontSize="32" FontWeight="Black" Foreground="{StaticResource Chrome}"/>
          <TextBlock x:Name="PlayHint" Style="{StaticResource Hint}" FontSize="13" Margin="0,4,0,20" Text="Feito para RTX séries 2000/3000/4000/5000, com suporte experimental a AMD. Escolha como jogar e clique em JOGAR. O F10 dentro do jogo ajusta o resto na hora."/>
          <!-- ETAPA 74: aviso para placas que nao sao NVIDIA (o VODKA nao da suporte) -->
          <Border x:Name="GpuWarn" Background="#2A0F2A" BorderBrush="#FF2BA8" BorderThickness="1" CornerRadius="8" Padding="16,12" Margin="0,0,0,14" Visibility="Collapsed">
            <StackPanel>
              <TextBlock x:Name="GpuWarnTitle" Text="Sua placa de vídeo não é suportada" FontSize="15" FontWeight="SemiBold" Foreground="#FF8FD6"/>
              <TextBlock x:Name="GpuWarnText" Style="{StaticResource Hint}" FontSize="13"/>
              <TextBlock x:Name="GpuWarnMore" Style="{StaticResource Hint}" FontSize="13"><Run Text="Outras versões do Larp, por placa: "/><Hyperlink x:Name="GpuWarnLink" NavigateUri="https://github.com/larpcity/larp/releases" Foreground="#FF8FD6">github.com/larpcity/larp/releases</Hyperlink></TextBlock>
            </StackPanel>
          </Border>

          <!-- ETAPA 95: teclas dentro do jogo. O F9 tem tres toques nos dois nucleos: FPS, painel completo, desligado -->
          <Border Background="#150C1A" BorderBrush="#3A1840" BorderThickness="1" CornerRadius="8" Padding="14,10" Margin="0,0,0,14">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="1.15*"/></Grid.ColumnDefinitions>
              <Border Background="#2A1530" BorderBrush="#FF2BA8" BorderThickness="1" CornerRadius="5" Padding="9,3" VerticalAlignment="Center" Margin="0,0,12,0"><TextBlock Text="F10" FontSize="13" FontWeight="Bold" Foreground="#FF8FD6"/></Border>
              <TextBlock Grid.Column="1" Style="{StaticResource Hint}" Margin="0,0,18,0" VerticalAlignment="Center" Text="Abre as configurações gráficas dentro do jogo. Aperte de novo para fechar."/>
              <Border Grid.Column="2" Background="#2A1530" BorderBrush="#FF2BA8" BorderThickness="1" CornerRadius="5" Padding="9,3" VerticalAlignment="Center" Margin="0,0,12,0"><TextBlock Text="F9" FontSize="13" FontWeight="Bold" Foreground="#FF8FD6"/></Border>
              <TextBlock Grid.Column="3" Style="{StaticResource Hint}" Margin="0" VerticalAlignment="Center" Text="Mostra o FPS. Aperte de novo para ver o painel completo e mais uma vez para desligar."/>
            </Grid>
          </Border>

          <!-- geracao de quadros -->
          <Border Style="{StaticResource Panel}">
            <StackPanel>
              <Grid Margin="0,-4,10,8">
                <TextBlock Style="{StaticResource Section}" Margin="0" VerticalAlignment="Center" Text="GERAÇÃO DE QUADROS"/>
                <TextBlock HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,156,0" FontSize="12" Foreground="{StaticResource Muted}"><Run Text="Recomendado: "/><Run Text="ligada" Foreground="#FF8FD6" FontWeight="SemiBold"/></TextBlock>
                <Border HorizontalAlignment="Right" Background="#1A1222" BorderBrush="{StaticResource Line}" BorderThickness="1" CornerRadius="7" Padding="2">
                  <StackPanel Orientation="Horizontal">
                    <RadioButton x:Name="FgOn" GroupName="fg" Style="{StaticResource Switch}" IsChecked="True"><TextBlock Text="Ligada" FontSize="12" FontWeight="SemiBold"/></RadioButton>
                    <RadioButton x:Name="FgOff" GroupName="fg" Style="{StaticResource Switch}"><TextBlock Text="Desligada" FontSize="12" FontWeight="SemiBold"/></RadioButton>
                  </StackPanel>
                </Border>
              </Grid>
              <StackPanel x:Name="GenBox">
              <RadioButton x:Name="ModeDlss" GroupName="mode" Style="{StaticResource CardOption}">
                <Grid>
                  <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
                  <StackPanel>
                    <TextBlock Style="{StaticResource Title}" FontSize="17"><Run Text="MFG Super Motion"/><Run Text="  ·  DLSS Frame Generation" Foreground="#FF8FD6" FontSize="13"/></TextBlock>
                    <TextBlock Style="{StaticResource Hint}" Text="O DLSS Frame Generation da NVIDIA liberado nas RTX 2000 e 3000. Usa o movimento e a profundidade reais do jogo: a sensação de fluidez mais forte do VICY67, até 6x."/>
                  </StackPanel>
                  <Border x:Name="DlssBadge" Grid.Column="1" Style="{StaticResource Badge}" VerticalAlignment="Top" Margin="12,2,0,0" Padding="9,3"><TextBlock Text="RECOMENDADO" FontSize="10.5" FontWeight="Bold" Foreground="#FFFFFF"/></Border>
                </Grid>
              </RadioButton>

              <Border x:Name="PresetBox" Background="#120A18" BorderBrush="#3A1840" BorderThickness="1" CornerRadius="8" Padding="14,4,4,4" Margin="16,0,10,12">
                <StackPanel>
                  <TextBlock Style="{StaticResource Section}" Margin="0,8,0,8" Text="ESTILO DO MFG SUPER MOTION"/>
                  <UniformGrid Columns="2">
                    <RadioButton x:Name="PresetC" GroupName="preset" Style="{StaticResource CardOption}">
                      <StackPanel>
                        <TextBlock Style="{StaticResource Title}" Text="Fluidez Máxima"/>
                        <TextBlock Style="{StaticResource Hint}" Text="O movimento mais liso possível. A imagem fica um pouco mais suave nas bordas e em fios finos."/>
                      </StackPanel>
                    </RadioButton>
                    <RadioButton x:Name="PresetA" GroupName="preset" Style="{StaticResource CardOption}">
                      <StackPanel>
                        <WrapPanel><TextBlock Style="{StaticResource Title}" Text="Fluidez alta, imagem mais limpa" Margin="0,0,8,0"/><Border Style="{StaticResource Badge}" Margin="0,2,0,0"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#FFFFFF"/></Border></WrapPanel>
                        <TextBlock Style="{StaticResource Hint}" Text="Modelo completo: fios, bordas e o personagem mais definidos, com movimento um pouco menos suave."/>
                      </StackPanel>
                    </RadioButton>
                  </UniformGrid>
                </StackPanel>
              </Border>

              <TextBlock x:Name="OtherGenTitle" Style="{StaticResource Section}" Text="OUTROS GERADORES"/>
              <UniformGrid x:Name="OtherGenGrid" Columns="2">
                <RadioButton x:Name="ModeNative" GroupName="mode" Style="{StaticResource CardOption}">
                  <StackPanel>
                    <WrapPanel><TextBlock Style="{StaticResource Title}" Text="DLSS FG nativo" Margin="0,0,8,0"/><Border x:Name="NativeBadge" Style="{StaticResource Badge}" Margin="0,2,0,0" Visibility="Collapsed"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#FFFFFF"/></Border></WrapPanel>
                    <TextBlock x:Name="NativeHint" Style="{StaticResource Hint}" Text="Tem RTX 40 ou 50? Esta é a melhor opção possível: usa o Frame Generation nativo da sua placa, sem mods. RTX 50 até 6x, RTX 40 em 2x."/>
                  </StackPanel>
                </RadioButton>
                <RadioButton x:Name="ModeMvfg" GroupName="mode" Style="{StaticResource CardOption}" Visibility="Collapsed">
                  <StackPanel>
                    <WrapPanel><TextBlock Style="{StaticResource Title}" Text="MVFG" Margin="0,0,8,0"/><Border x:Name="MvfgBadge" Style="{StaticResource Badge}" Margin="0,2,0,0"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#FFFFFF"/></Border></WrapPanel>
                    <TextBlock Style="{StaticResource Hint}" Text="O gerador de quadros do Larp, que não depende da marca da placa. Vai até 6x. Quanto menos, mais limpa a imagem."/>
                  </StackPanel>
                </RadioButton>
                <RadioButton x:Name="ModeXess" GroupName="mode" Style="{StaticResource CardOption}" Visibility="Collapsed">
                  <StackPanel>
                    <WrapPanel><TextBlock Style="{StaticResource Title}" Text="XeSS FG" Margin="0,0,8,0"/><Border x:Name="XessBadge" Style="{StaticResource Badge}" Margin="0,2,0,0"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#FFFFFF"/></Border></WrapPanel>
                    <TextBlock Style="{StaticResource Hint}" Text="O gerador de quadros da Intel, que também funciona em placas AMD. Só 2x."/>
                  </StackPanel>
                </RadioButton>
                <RadioButton x:Name="ModeFsr" GroupName="mode" Style="{StaticResource CardOption}">
                  <StackPanel>
                    <WrapPanel><TextBlock Style="{StaticResource Title}" Text="FSR 3 FG" Margin="0,0,8,0"/><Border x:Name="FsrBadge" Style="{StaticResource Badge}" Margin="0,2,0,0" Visibility="Collapsed"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#FFFFFF"/></Border></WrapPanel>
                    <TextBlock Style="{StaticResource Hint}" Text="O gerador de quadros da AMD (FSR). Imagem boa e leve, mas só 2x."/>
                  </StackPanel>
                </RadioButton>
              </UniformGrid>
              </StackPanel>
            </StackPanel>
          </Border>

          <!-- multiplicador e console -->
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="1.3*"/><ColumnDefinition Width="14"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <Border Grid.Column="0" Style="{StaticResource Panel}" Padding="18,16,10,14">
              <StackPanel>
                <TextBlock Style="{StaticResource Section}" Text="MULTIPLICADOR"/>
                <StackPanel x:Name="MultPanel" Orientation="Horizontal">
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="2x"><TextBlock Text="2x" FontWeight="SemiBold"/></RadioButton>
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="3x"><TextBlock Text="3x" FontWeight="SemiBold"/></RadioButton>
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="4x"><StackPanel Orientation="Horizontal"><TextBlock Text="4x" FontWeight="SemiBold" VerticalAlignment="Center"/><Border x:Name="Mult4Badge" Style="{StaticResource Badge}" Margin="8,0,0,0"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#FFFFFF"/></Border></StackPanel></RadioButton>
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="5x"><TextBlock Text="5x" FontWeight="SemiBold"/></RadioButton>
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="6x"><TextBlock Text="6x" FontWeight="SemiBold"/></RadioButton>
                </StackPanel>
                <TextBlock x:Name="MultHint" Style="{StaticResource Hint}" Margin="0,10,8,0"/>
              </StackPanel>
            </Border>
            <Border Grid.Column="2" Style="{StaticResource Panel}" Padding="18,16,8,4">
              <StackPanel>
                <TextBlock Style="{StaticResource Section}" Text="CONSOLE"/>
                <UniformGrid Columns="2">
                  <RadioButton x:Name="ConS" GroupName="console" Style="{StaticResource CardOption}">
                    <StackPanel>
                      <TextBlock Style="{StaticResource Title}" Text="Series S"/>
                      <TextBlock Style="{StaticResource Hint}" Text="Mais leve. Recomendado."/>
                    </StackPanel>
                  </RadioButton>
                  <RadioButton x:Name="ConX" GroupName="console" Style="{StaticResource CardOption}">
                    <StackPanel>
                      <TextBlock Style="{StaticResource Title}" Text="Series X"/>
                      <TextBlock Style="{StaticResource Hint}" Text="Gráficos base mais altos, mais pesado."/>
                    </StackPanel>
                  </RadioButton>
                </UniformGrid>
              </StackPanel>
            </Border>
          </Grid>

          <!-- VICY67: preparo dos shaders, como no VODKA (Completo / Rapido / Desligado) -->
          <Border Style="{StaticResource Panel}" Padding="18,16,10,14">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="PREPARO DOS SHADERS"/>
              <StackPanel Orientation="Horizontal">
                <RadioButton x:Name="PrepFull" GroupName="prepmode" Style="{StaticResource Pill}"><StackPanel Orientation="Horizontal"><TextBlock Text="Completo" FontWeight="SemiBold" VerticalAlignment="Center"/><Border Style="{StaticResource Badge}" Margin="8,0,0,0"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#FFFFFF"/></Border></StackPanel></RadioButton>
                <RadioButton x:Name="PrepFast" GroupName="prepmode" Style="{StaticResource Pill}"><TextBlock Text="Rápido" FontWeight="SemiBold"/></RadioButton>
                <RadioButton x:Name="PrepOff" GroupName="prepmode" Style="{StaticResource Pill}"><TextBlock Text="Desligado" FontWeight="SemiBold"/></RadioButton>
              </StackPanel>
              <TextBlock x:Name="PrepHint" Style="{StaticResource Hint}" Margin="0,10,8,0" TextWrapping="Wrap"/>
            </StackPanel>
          </Border>

          <!-- pasta do jogo -->
          <Border Style="{StaticResource Panel}" Padding="18,14,14,14">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center">
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,4" Text="PASTA DO JOGO"/>
                <TextBlock x:Name="GameDirText" FontSize="13" Foreground="#F7F2FA" TextTrimming="CharacterEllipsis"/>
              </StackPanel>
              <Button x:Name="BtnGameDir" Grid.Column="1" Style="{StaticResource Btn}" Content="Trocar pasta" VerticalAlignment="Center" FontSize="12.5"/>
            </Grid>
          </Border>

          <!-- ETAPA 70: saves (abrir a pasta e importar de outra instalacao) -->
          <Border Style="{StaticResource Panel}" Padding="18,14,14,14">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center" Margin="0,0,12,0">
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,4" Text="SAVES"/>
                <TextBlock x:Name="SaveText" FontSize="13" Foreground="#F7F2FA" TextWrapping="Wrap"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="12" Text="Importar traz o save de outra pasta do VICY67, VICY67, Larp ou VODKA. O save atual vira backup antes."/>
              </StackPanel>
              <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                <Button x:Name="BtnSaveOpen" Style="{StaticResource Btn}" Content="Abrir pasta" FontSize="12.5" Margin="0,0,8,0"/>
                <Button x:Name="BtnSaveImport" Style="{StaticResource Btn}" FontSize="12.5"><TextBlock Text="Importar save" FontWeight="SemiBold" Foreground="#FF8FD6"/></Button>
              </StackPanel>
            </Grid>
          </Border>

          <Border Background="#150C1A" BorderBrush="#3A1840" BorderThickness="1" CornerRadius="8" Padding="14,10" Margin="0,0,0,6">
            <TextBlock Style="{StaticResource Hint}" Margin="0">
              <Run Text="Dicas:" Foreground="#FF8FD6" FontWeight="Bold"/>
              <Run Text=" o F10 dentro do jogo continua ajustando tudo na hora. Feche Discord e navegador para sobrar RAM. Se algo ficar estranho, use Restaurar padrão com o jogo fechado."/>
            </TextBlock>
          </Border>
        </StackPanel>
      </ScrollViewer>

      <!-- pagina Graficos Avancados (ETAPA 44): as opcoes graficas do F10, montadas pelo codigo a partir de bin\graficos-avancados.txt -->
      <Grid x:Name="PageGraphics" Grid.Row="1" Margin="34,0,22,0" Visibility="Collapsed">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
        <StackPanel Grid.Row="0">
          <TextBlock Text="Gráficos Avançados" FontSize="32" FontWeight="Black" Foreground="{StaticResource Chrome}"/>
          <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,4,0,14" Text="As mesmas opções gráficas do F10, para ajustar antes de abrir o jogo. Cada mudança é salva na hora no settings.ini. Padrão do jogo: deixa o valor que o jogo usaria. Geração de quadros e multiplicador ficam na aba Jogar."/>
          <WrapPanel x:Name="GraphicsTabs" Margin="0,0,0,8"/>
        </StackPanel>
        <ScrollViewer x:Name="GraphicsScroll" Grid.Row="1" VerticalScrollBarVisibility="Hidden" Padding="0,0,0,10">
          <StackPanel x:Name="GraphicsList"/>
        </ScrollViewer>
      </Grid>

      <!-- pagina Sobre -->
      <ScrollViewer x:Name="PageGuide" Grid.Row="1" VerticalScrollBarVisibility="Auto" Padding="34,0,12,10" Visibility="Collapsed">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock Text="Orientações" FontSize="32" FontWeight="Black" Foreground="{StaticResource Chrome}" Margin="0,0,0,6"/>
          <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,18" Text="Tudo o que ajuda o jogo a rodar liso e sem travadas na nossa build."/>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="1. ARQUIVO DE PAGINAÇÃO NO DISCO LOCAL C: (O MAIS IMPORTANTE)"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="O jogo usa muita memória. Quando a RAM enche, o Windows usa o arquivo de paginação no lugar dela. Se ele estiver num HD comum ou em outro disco, o jogo congela e engasga."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Altamente recomendado: deixe o arquivo de paginação só no Disco Local C:, de preferência num SSD NVMe, o mesmo do jogo. Deixe uns 40 GB livres no C:."/>
              <TextBlock x:Name="GuidePagefile" Style="{StaticResource Hint}" FontSize="13.5" Foreground="#FF8FD6" Margin="0,2,0,10" TextWrapping="Wrap"/>
              <TextBlock Style="{StaticResource Section}" Margin="0,4,0,8" Text="COMO TROCAR"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="1.  Aperte Win + R, digite sysdm.cpl e aperte Enter."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="2.  Na aba Avançado, em Desempenho, clique em Configurações."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="3.  De novo na aba Avançado, em Memória virtual, clique em Alterar."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="4.  Desmarque &quot;Gerenciar automaticamente o tamanho do arquivo de paginação de todas as unidades&quot;."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="5.  Clique na unidade C:, marque &quot;Tamanho gerenciado pelo sistema&quot; e clique em Definir."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="6.  Clique em cada outra unidade (D:, E:...), marque &quot;Sem arquivo de paginação&quot; e clique em Definir."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="7.  Clique em OK em todas as janelas e reinicie o PC."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="2. JOGO E VICY67 NUM SSD"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Deixe a pasta do jogo e a pasta do VICY67 num SSD, de preferência NVMe. Num HD comum, o jogo demora muito para carregar e engasga ao andar pela cidade."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="3. PRIMEIRA ABERTURA: ESPERE OS SHADERS"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Na primeira vez, e depois de cada atualização, aparece &quot;Compilando pipelines&quot; no topo da tela. Deixe terminar: pode levar vários minutos. Nesse tempo o jogo fica mais lento e com engasgos, e isso é normal."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Depois disso, o jogo abre em poucos segundos. Não apague a pasta cache: é nela que ficam os shaders prontos."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="4. CACHE DE SHADERS DA NVIDIA"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="No Painel de Controle da NVIDIA, em Gerenciar as configurações em 3D, mude &quot;Tamanho do cache do sombreador&quot; para 10 GB ou Ilimitado. Com o padrão, o cache enche e o jogo volta a compilar."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="5. AGENDAMENTO DE GPU ACELERADO POR HARDWARE"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Ligue em Configurações do Windows &gt; Sistema &gt; Tela &gt; Gráficos &gt; Alterar configurações gráficas padrão. Reinicie o PC depois. O Frame Generation precisa dele ligado."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="6. DRIVER DE VÍDEO E PROGRAMAS ABERTOS"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Mantenha o driver da NVIDIA atualizado."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Com 16 GB de RAM, feche navegador, Discord com vídeo e outros programas pesados antes de jogar: sobra mais memória para o jogo."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="7. DENTRO DO JOGO"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="F10 abre as configurações. Q/E (LB/RB no controle) trocam de aba, as setas mudam a opção na hora e M troca para o menu clássico."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="F9 mostra o FPS. No segundo toque aparece o painel completo, e no terceiro o contador é desligado."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Prefira o modo de exibição sem borda. Trocar o modo de exibição com a geração de quadros ligada pode congelar a tela por alguns segundos."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Para mexer no settings.ini à mão, feche o jogo antes."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="8. CONTROLE"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Ligue o controle antes de abrir o jogo. Com ele ligado, o jogo mostra os botões do controle e esconde o cursor do mouse."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center" Margin="0,0,12,0">
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,6" Text="DÚVIDAS E AJUDA"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5"><Run Text="Precisa de ajuda ou tem alguma dúvida? Abra uma issue no GitHub do VICY67: "/><Run Text="github.com/GelattoGames/VICY67" Foreground="#FF8FD6" FontWeight="Bold"/></TextBlock>
              </StackPanel>
              <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                <Button x:Name="BtnServerGuide" Style="{StaticResource Btn}" Content="Abrir Issues" FontSize="12.5" Margin="0,0,8,0"/>
                <Button x:Name="BtnDiscordGuide" Style="{StaticResource Btn}" Content="Copiar link" FontSize="12.5"/>
              </StackPanel>
            </Grid>
          </Border>
        </StackPanel>
      </ScrollViewer>
      <ScrollViewer x:Name="PageFixes" Grid.Row="1" VerticalScrollBarVisibility="Auto" Padding="34,0,12,10" Visibility="Collapsed">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock Text="Correções realizadas" FontSize="32" FontWeight="Black" Foreground="{StaticResource Chrome}" Margin="0,0,0,6"/>
          <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,18" Text="Tudo o que foi corrigido e melhorado até agora, herdado do StivenLVDK, incluindo erros do VODKA e do Larp que a build resolveu."/>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="DESEMPENHO E ESTABILIDADE"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Menos engasgos durante o jogo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Correção oficial da NVIDIA para os blocos que apareciam nas sombras do sol."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Menos uso de memória RAM: acabou com os congelamentos em PCs com 16 GB."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Shaders compilados em 4 threads: a primeira abertura fica mais rápida."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Núcleo trocado para o VODKA, mais rápido e estável, e atualizado para a versão 0.6.3."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Suporte experimental a placas AMD: o launcher detecta a placa e abre o núcleo do Larp nas AMD e o VODKA nas NVIDIA."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Núcleo para AMD trocado para o larp-amd 4.7.3, com todas as nossas melhorias mantidas."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Abertura em uns 10 segundos depois da primeira vez (VODKA 0.5.5)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Mais pipelines preparados no carregamento, para reduzir travadas em cutscenes e áreas movimentadas (VODKA 0.6.0). Quanto mais RAM livre, melhor."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigidas a franja colorida na beira da água e geometrias inválidas no ray tracing (VODKA 0.6.0)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigidos os blocos brancos e rosa na fumaça das boates (VODKA 0.6.1)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Menos travadas ao mirar, dar zoom e em tiroteios (VODKA 0.6.1 e 0.6.2)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="O menu inicial responde enquanto os pipelines compilam (VODKA 0.6.3)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigida a fumaça e as explosões vermelhas/laranja à noite e em lugares fechados."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigido o chuviscado que aparecia no DLSS Ray Reconstruction."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Novas resoluções 16:10 (1920x1200, 2560x1600 e outras)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Resolução até 4K fácil de escolher no launcher e também no F10, em NVIDIA e AMD."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="DLSS padrão em Balanceado: melhor equilíbrio entre imagem e FPS."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="GERAÇÃO DE QUADROS"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="MFG Super Motion: o DLSS Frame Generation liberado nas RTX 2000 e 3000."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Geração de quadros liberada até 6x (o VODKA oficial vai até 4x)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Estilo &quot;Fluidez alta, imagem mais limpa&quot; (modelo completo) como padrão recomendado."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="DLSS FG nativo para RTX 40 e 50, sem mods. Nas RTX 50, já vem marcado e vai até 6x."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="XeSS FG, o gerador da Intel, nas placas AMD (2x). O MVFG continua, até 6x."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Chave para desligar a geração de quadros direto no launcher, em NVIDIA e AMD."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="O 6x não cai mais para 4x quando o Frame Generation é religado (depois de um Alt+Tab, por exemplo)."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="MENU F10 E PAINEL F9"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="F10, painel F9 e aviso de compilação traduzidos para português, com 25 opções que faltavam."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="F10 com visual novo (o do Larp): abas no topo e a explicação de cada opção ao lado. A tecla M volta para o menu clássico."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigido o travamento ao mexer nas opções do F10 com as setas."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Setas mudam a opção na hora; LB/RB (ou Q/E) trocam de aba."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigido o jogo sem controle depois de fechar o F10 (precisava clicar para voltar a jogar)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="O rodapé do F10 mostra os botões do controle quando ele está ligado."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Painel F9 com o FPS da geração de quadros em destaque e o FPS base do jogo ao lado."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="CONTROLE E MOUSE"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Um analógico com drift leve não trava mais o controle nem troca os ícones da tela para o teclado."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Com o controle ligado, os ícones do jogo ficam sempre os do controle."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Cursor do Windows escondido no jogo, no mapa e nos menus quando o controle está em uso."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="LAUNCHER"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Launcher próprio do VICY67, em preto e rosa, com a escolha da pasta do jogo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Gráficos Avançados: mais de 100 opções gráficas em abas por categoria, para ajustar fora do jogo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Aviso quando sai uma versão nova, e pacote de atualização para quem já tem a build."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Importar save acha sozinho os saves do Larp, do LarpCity e do VODKA, e faz backup do atual antes."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigida a confirmação do Importar save, que dizia 0 jogos salvos mesmo quando havia save."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Aviso do Agendamento de GPU acelerado por hardware, sem o falso &quot;desligado&quot;."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="&quot;Restaurar padrão&quot; volta tudo ao padrão do VICY67, inclusive o menu F10 novo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Título da janela do jogo com o nome VICY67."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2BA8" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="AMD (experimental): F9, F10 e aviso de compilação com o mesmo visual preto e rosa da versão NVIDIA."/></Grid>
            </StackPanel>
          </Border>
        </StackPanel>
      </ScrollViewer>
<!-- >>> SO-NO-ZIP -->
      <ScrollViewer x:Name="PageSupport" Grid.Row="1" VerticalScrollBarVisibility="Hidden" Padding="34,0,30,10" Visibility="Collapsed">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock FontSize="30" FontWeight="Bold" Margin="0,0,0,6"><Run Text="Apoie meu projeto"/><Run Text="  (opcional)" FontSize="17" FontWeight="Normal" Foreground="#B3A6C2"/></TextBlock>
          <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,18" Text="O VICY67 é gratuito para todos. Esta página é só para quem quiser dar uma força."/>
          <Border Style="{StaticResource Panel}" Padding="20,18,20,18">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Foreground="#FF2BA8" Text="MUITO OBRIGADO POR ESTAR AQUI!"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="14" Text="Fico muito feliz que você esteja usando o VICY67. Só de você jogar e me contar o que achou, já me ajuda bastante."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="14" Margin="0,10,0,0" Text="Eu cuido de tudo sozinho, no meu tempo livre e com muito carinho: a programação, os testes, a tradução, os vídeos e o suporte no servidor do Discord."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="14" Margin="0,10,0,0" Text="Para programar e recompilar a build, conto com ferramentas de inteligência artificial, que são pagas. Hoje esses gastos saem do meu bolso, e faço isso com gosto, porque amo este projeto e a franquia GTA fez parte da minha infância."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="14" Margin="0,10,0,0" Text="Se não puder contribuir, está tudo bem, de verdade! Um like no vídeo, um log enviado ou uma ajuda a quem está começando já significam muito para mim."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="20,18,20,18">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Border Background="White" CornerRadius="8" Padding="5" VerticalAlignment="Top" Margin="0,0,24,0">
                <Image x:Name="PixImg" Width="200" Height="200" RenderOptions.BitmapScalingMode="HighQuality"/>
              </Border>
              <StackPanel Grid.Column="1" VerticalAlignment="Center">
                <TextBlock Style="{StaticResource Section}" Foreground="#FF2BA8" Text="SE QUISER ME INCENTIVAR A CONTINUAR"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="14" Text="Se gostou do meu trabalho e quiser fazer um agrado, fique à vontade para usar o Pix ao lado, com o valor que preferir. Qualquer ajuda é recebida com muita gratidão e me anima a continuar melhorando o projeto. A build e o suporte são os mesmos para todo mundo."/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,12,0,0"><Run Text="Por segurança, confira o nome no app do banco: "/><Run Text="Silveira Software" Foreground="#FF8FD6" FontWeight="Bold"/></TextBlock>
                <Button x:Name="BtnPix" Style="{StaticResource Btn}" Content="Copiar código Pix" HorizontalAlignment="Left" Margin="0,14,0,0"/>
              </StackPanel>
            </Grid>
          </Border>
          <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="2,2,0,0"><Run Text="Obrigado de coração por fazer parte disso! "/><Run Text="&#x2665;" Foreground="#FF2BA8"/></TextBlock>
          <TextBlock Style="{StaticResource Hint}" FontSize="12" Margin="2,8,0,12" Text="Projeto de fã, sem ligação com a Rockstar Games. Fork baseado no VODKA e no Larp."/>
        </StackPanel>
      </ScrollViewer>
<!-- <<< SO-NO-ZIP -->
      <ScrollViewer x:Name="PageAbout" Grid.Row="1" VerticalScrollBarVisibility="Hidden" Padding="34,0,30,10" Visibility="Collapsed">
        <StackPanel>
          <TextBlock Text="Sobre e créditos" FontSize="32" FontWeight="Black" Foreground="{StaticResource Chrome}" Margin="0,0,0,20"/>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="O QUE É O VICY67"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Text="O VICY67 é o launcher da GelattoGames para jogar com as melhores features do Larp e do VODKA, unidas e otimizadas. É um fork do StivenLVDK v3.8, com o visual e a distribuição da GelattoGames."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,8,0,0" Text="Tudo traduzido para português, com a geração de quadros (MFG Super Motion) liberada em até 6x para as placas de vídeo RTX das séries 2000 e 3000."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="QUEM FEZ"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5"><Run Text="VICY67 por "/><Run Text="Silveira Software" Foreground="#FF8FD6" FontWeight="Bold"/><Run Text=" · GelattoGames. Baseado no StivenLVDK, build de "/><Run Text="Stiven Melo" Foreground="#FF8FD6" FontWeight="Bold"/><Run Text="."/></TextBlock>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center" Margin="0,0,12,0">
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,6" Text="DÚVIDAS E AJUDA"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5"><Run Text="Precisa de ajuda ou tem alguma dúvida? Abra uma issue no GitHub do VICY67: "/><Run Text="github.com/GelattoGames/VICY67" Foreground="#FF8FD6" FontWeight="Bold"/></TextBlock>
              </StackPanel>
              <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                <Button x:Name="BtnServerAbout" Style="{StaticResource Btn}" Content="Abrir Issues" FontSize="12.5" Margin="0,0,8,0"/>
                <Button x:Name="BtnDiscord" Style="{StaticResource Btn}" Content="Copiar link" FontSize="12.5"/>
              </StackPanel>
            </Grid>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="CRÉDITOS"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8"><Run Text="StivenLVDK, por Stiven Melo, GPL-3.0 (a base deste launcher e dos núcleos recompilados): "/><Hyperlink NavigateUri="https://github.com/Stiven0101/StivenLVDK" Foreground="#FF8FD6">github.com/Stiven0101/StivenLVDK</Hyperlink></TextBlock>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8"><Run Text="Larp (LarpCity), o projeto original e base das features, GPL-3.0: "/><Hyperlink NavigateUri="https://github.com/larpcity/larp" Foreground="#FF8FD6">github.com/larpcity/larp</Hyperlink></TextBlock>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8"><Run Text="larp-amd, por iceboerg00, GPL-3.0 (a base do núcleo para AMD): "/><Hyperlink NavigateUri="https://github.com/iceboerg00/larp-amd" Foreground="#FF8FD6">github.com/iceboerg00/larp-amd</Hyperlink></TextBlock>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8"><Run Text="VODKA, por skuza, GPL-3.0 (o núcleo para NVIDIA, aqui recompilado com 6x e em português): "/><Hyperlink NavigateUri="https://github.com/skuza-oss/vodka" Foreground="#FF8FD6">github.com/skuza-oss/vodka</Hyperlink></TextBlock>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8" Text="MFG Super Motion (dlssg_sm86), por sdli1995, MIT."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Text="NVIDIA Streamline e DLSS. Intel XeSS Frame Generation."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="VICY67 NO GITHUB"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13"><Hyperlink NavigateUri="https://github.com/GelattoGames/VICY67" Foreground="#FF8FD6">github.com/GelattoGames/VICY67</Hyperlink></TextBlock>
            </StackPanel>
          </Border>
        </StackPanel>
      </ScrollViewer>
    </Grid>

    <!-- barra de acao -->
    <Border Grid.Row="1" Grid.ColumnSpan="2" Background="#F00E0914" BorderThickness="0,1.5,0,0" Padding="20,12,20,12">
      <Border.BorderBrush><LinearGradientBrush StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#00FF2BA8" Offset="0"/><GradientStop Color="#AAFF2BA8" Offset="0.55"/><GradientStop Color="#FFFF7A2F" Offset="1"/></LinearGradientBrush></Border.BorderBrush>
      <Grid>
        <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
          <Ellipse Width="8" Height="8" Fill="#FF2BA8" Margin="0,0,10,0" VerticalAlignment="Center"/>
          <TextBlock x:Name="Status" Style="{StaticResource Hint}" Margin="0" Text="Pronto para jogar." VerticalAlignment="Center" MaxWidth="360" TextTrimming="CharacterEllipsis"/>
        </StackPanel>
        <Button x:Name="BtnPrepare" Grid.Column="1" Style="{StaticResource Btn}" Margin="0,0,10,0"><TextBlock Text="Preparar shaders" FontWeight="SemiBold" Foreground="#FF8FD6"/></Button>
        <Button x:Name="BtnRestore" Grid.Column="2" Style="{StaticResource Btn}" Content="Restaurar padrão" Margin="0,0,10,0"/>
        <Button x:Name="BtnFolder" Grid.Column="3" Style="{StaticResource Btn}" Content="Abrir pasta" Margin="0,0,14,0"/>
        <Button x:Name="BtnPlay" Grid.Column="4" Cursor="Hand">
          <Button.Template>
            <ControlTemplate TargetType="Button">
              <Border x:Name="b" CornerRadius="10" Padding="44,13" Background="{StaticResource Sunset}">
                <Border.Effect><DropShadowEffect Color="#FF2BA8" BlurRadius="26" ShadowDepth="0" Opacity="0.75"/></Border.Effect>
                <StackPanel Orientation="Horizontal">
                  <TextBlock Text="&#x25B6;" FontSize="14" Foreground="#FFFFFF" VerticalAlignment="Center" Margin="0,0,10,0"/>
                  <TextBlock Text="JOGAR" FontSize="18" FontWeight="Black" Foreground="#FFFFFF"/>
                </StackPanel>
              </Border>
              <ControlTemplate.Triggers>
                <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="{StaticResource SunsetHot}"/></Trigger>
                <Trigger Property="IsEnabled" Value="False"><Setter TargetName="b" Property="Opacity" Value="0.4"/></Trigger>
              </ControlTemplate.Triggers>
            </ControlTemplate>
          </Button.Template>
        </Button>
      </Grid>
    </Border>

    <!-- primeira vez: escolher a pasta do jogo -->
    <Border x:Name="Welcome" Grid.RowSpan="2" Grid.ColumnSpan="2" Background="#F00A0710" Visibility="Collapsed">
      <Border Background="#17101F" BorderBrush="{StaticResource Sunset}" BorderThickness="1.5" CornerRadius="16"
              Width="560" Padding="34,30" HorizontalAlignment="Center" VerticalAlignment="Center">
        <StackPanel>
          <Image x:Name="WelcomeLogo" Height="240" HorizontalAlignment="Center" Margin="0,-10,0,8" RenderOptions.BitmapScalingMode="HighQuality"><Image.Effect><DropShadowEffect Color="#FF2BA8" BlurRadius="30" ShadowDepth="0" Opacity="0.5"/></Image.Effect></Image>
          <TextBlock FontSize="34" FontWeight="Black" HorizontalAlignment="Center">
            <Run Text="Bem-vindo ao " Foreground="#F7F2FA"/><Run Text="VICY" Foreground="#F7F2FA"/><Run Text="67" Foreground="#FF2BA8"/>
          </TextBlock>
          <TextBlock Style="{StaticResource Hint}" FontSize="14" TextAlignment="Center" Margin="0,14,0,0"
                     Text="Para começar, escolha a pasta raiz do jogo: a pasta que tem o arquivo game_scarlett_master.exe."/>
          <TextBlock Style="{StaticResource Hint}" TextAlignment="Center" Margin="0,8,0,0"
                     Text="Isso só é pedido uma vez. Depois é só escolher como jogar e clicar em JOGAR."/>
          <Button x:Name="BtnWelcome" Style="{StaticResource Btn}" Margin="0,24,0,0" HorizontalAlignment="Center" FontSize="15">
            <TextBlock Text="Escolher pasta do jogo" FontWeight="SemiBold" Foreground="#FF8FD6"/>
          </Button>
          <TextBlock x:Name="WelcomeStatus" Style="{StaticResource Hint}" TextAlignment="Center" Foreground="#FF6B6B" Margin="0,12,0,0"/>
          <Button x:Name="BtnWelcomeClose" Style="{StaticResource Btn}" Margin="0,18,0,0" HorizontalAlignment="Center" Content="Fechar"/>
        </StackPanel>
      </Border>
    </Border>
    <!-- VICY67: preparo dos shaders antes de abrir o jogo, como o launcher do VODKA -->
    <Border x:Name="Prep" Grid.RowSpan="2" Grid.ColumnSpan="2" Background="#F00A0710" Visibility="Collapsed">
      <Border Background="#17101F" BorderBrush="{StaticResource Sunset}" BorderThickness="1.5" CornerRadius="16" Width="580" Padding="34,30" HorizontalAlignment="Center" VerticalAlignment="Center">
        <StackPanel>
          <Image x:Name="PrepLogo" Height="120" HorizontalAlignment="Center" Margin="0,-8,0,8" RenderOptions.BitmapScalingMode="HighQuality"/>
          <TextBlock FontSize="28" FontWeight="Black" HorizontalAlignment="Center"><Run Text="Preparando os " Foreground="#F7F2FA"/><Run Text="shaders" Foreground="#FF2BA8"/></TextBlock>
          <TextBlock x:Name="PrepDesc" Style="{StaticResource Hint}" FontSize="13.5" TextAlignment="Center" Margin="0,12,0,18" TextWrapping="Wrap"
                     Text="Compilando os shaders antes de abrir o jogo, para não engasgar enquanto você joga. Na primeira vez pode levar bastante tempo; depois só confere o cache e abre rápido."/>
          <ProgressBar x:Name="PrepBar" Height="12" Minimum="0" Maximum="100" Value="0" IsIndeterminate="True" Foreground="{StaticResource Sunset}" Background="#120A18" BorderBrush="#3A1840"/>
          <Grid Margin="0,10,0,0">
            <TextBlock x:Name="PrepText" Style="{StaticResource Hint}" FontSize="13" Margin="0" Text="Iniciando..."/>
            <TextBlock x:Name="PrepTime" Style="{StaticResource Hint}" FontSize="13" Margin="0" HorizontalAlignment="Right" Text=""/>
          </Grid>
          <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,24,0,0">
            <Button x:Name="BtnPrepSkip" Style="{StaticResource Btn}" Content="Pular e jogar agora" Margin="0,0,10,0"/>
            <Button x:Name="BtnPrepCancel" Style="{StaticResource Btn}" Content="Cancelar"/>
          </StackPanel>
        </StackPanel>
      </Border>
    </Border>
    <!-- VICY67: atualizacao automatica pela Release mais nova do GitHub -->
    <Border x:Name="Upd" Grid.RowSpan="2" Grid.ColumnSpan="2" Background="#F00A0710" Visibility="Collapsed">
      <Border Background="#17101F" BorderBrush="{StaticResource Sunset}" BorderThickness="1.5" CornerRadius="16" Width="580" Padding="34,30" HorizontalAlignment="Center" VerticalAlignment="Center">
        <StackPanel>
          <Image x:Name="UpdLogo" Height="120" HorizontalAlignment="Center" Margin="0,-8,0,8" RenderOptions.BitmapScalingMode="HighQuality"/>
          <TextBlock FontSize="28" FontWeight="Black" HorizontalAlignment="Center"><Run Text="Atualizando o " Foreground="#F7F2FA"/><Run Text="VICY67" Foreground="#FF2BA8"/></TextBlock>
          <TextBlock x:Name="UpdDesc" Style="{StaticResource Hint}" FontSize="13.5" TextAlignment="Center" Margin="0,12,0,18" TextWrapping="Wrap"/>
          <ProgressBar x:Name="UpdBar" Height="12" Minimum="0" Maximum="100" Value="0" IsIndeterminate="True" Foreground="{StaticResource Sunset}" Background="#120A18" BorderBrush="#3A1840"/>
          <TextBlock x:Name="UpdText" Style="{StaticResource Hint}" FontSize="13" Margin="0,10,0,0" Text="Conectando ao GitHub..."/>
          <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,24,0,0">
            <Button x:Name="BtnUpdLater" Style="{StaticResource Btn}" Content="Agora não"/>
          </StackPanel>
        </StackPanel>
      </Border>
    </Border>
    <!-- primeira vez: orientacao do arquivo de paginacao (ETAPA 66) -->
    <Border x:Name="Guide" Grid.RowSpan="2" Grid.ColumnSpan="2" Background="#F00A0710" Visibility="Collapsed">
      <Border Background="#17101F" BorderBrush="{StaticResource Sunset}" BorderThickness="1.5" CornerRadius="16" Width="640" Padding="32,26" HorizontalAlignment="Center" VerticalAlignment="Center">
        <StackPanel>
          <TextBlock FontSize="26" FontWeight="Black" HorizontalAlignment="Center"><Run Text="Antes de jogar" Foreground="#F7F2FA"/></TextBlock>
          <TextBlock Style="{StaticResource Hint}" FontSize="14" TextAlignment="Center" Margin="0,10,0,14" TextWrapping="Wrap" Text="É altamente recomendado deixar o arquivo de paginação do Windows no Disco Local C:, de preferência num SSD NVMe, junto com o jogo. Sem isso o jogo pode congelar e engasgar quando a memória RAM enche."/>
          <TextBlock x:Name="GuidePagefilePop" Style="{StaticResource Hint}" FontSize="13.5" Foreground="#FF8FD6" TextAlignment="Center" Margin="0,0,0,14" TextWrapping="Wrap"/>
          <Border Background="#120A18" BorderBrush="#3A1840" BorderThickness="1" CornerRadius="8" Padding="16,12,16,8">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Margin="0,0,0,8" Text="COMO TROCAR"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="1.  Aperte Win + R, digite sysdm.cpl e aperte Enter."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="2.  Na aba Avançado, em Desempenho, clique em Configurações."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="3.  De novo na aba Avançado, em Memória virtual, clique em Alterar."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="4.  Desmarque &quot;Gerenciar automaticamente o tamanho do arquivo de paginação de todas as unidades&quot;."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="5.  Clique na unidade C:, marque &quot;Tamanho gerenciado pelo sistema&quot; e clique em Definir."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="6.  Clique em cada outra unidade (D:, E:...), marque &quot;Sem arquivo de paginação&quot; e clique em Definir."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="7.  Clique em OK em todas as janelas e reinicie o PC."/>
            </StackPanel>
          </Border>
          <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,20,0,0">
            <Button x:Name="BtnGuideAll" Style="{StaticResource Btn}" Margin="0,0,10,0" Content="Ver todas as orientações"/>
            <Button x:Name="BtnGuideOk" Style="{StaticResource Btn}"><TextBlock Text="Entendi" FontWeight="SemiBold" Foreground="#FF8FD6"/></Button>
          </StackPanel>
          <TextBlock Style="{StaticResource Hint}" FontSize="12" TextAlignment="Center" Margin="0,12,0,0" Text="Esta janela só aparece uma vez. As orientações ficam na aba Orientações, no menu ao lado."/>
        </StackPanel>
      </Border>
    </Border>

  </Grid>
</Window>
'@

$win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$ui = @{}
'ModeDlss','ModeNative','NativeHint','ModeMvfg','ModeXess','ModeFsr','PresetBox','PresetC','PresetA','MultPanel','MultHint','ConS','ConX','FgOn','FgOff','GenBox',
'Prep','PrepBar','PrepText','PrepTime','BtnPrepSkip','BtnPrepCancel','PrepDesc','PrepFull','PrepFast','PrepOff','PrepHint','BtnPrepare',
'Upd','UpdDesc','UpdBar','UpdText','BtnUpdLater','BtnRestore','BtnFolder','BtnPlay','Status','UpdateBox','GameDirText','BtnGameDir','Welcome','BtnWelcome','WelcomeStatus' |
    ForEach-Object { $ui[$_] = $win.FindName($_) }
# ETAPA 40: janela sem a moldura do Windows (como o launcher do VODKA): arrastar, minimizar, fechar e as paginas.
$win.FindName('TitleBar').Add_MouseLeftButtonDown({ try { $win.DragMove() } catch {} })
$win.FindName('BtnMin').Add_Click({ $win.WindowState = 'Minimized' })
$win.FindName('BtnClose').Add_Click({ $win.Close() })
$win.FindName('BtnWelcomeClose').Add_Click({ $win.Close() })
$pages = @('PagePlay', 'PageGraphics', 'PageFixes', 'PageAbout', 'PageGuide')
function Show-Page([string]$name) {
    foreach ($p in $pages) { $win.FindName($p).Visibility = $(if ($p -eq $name) { 'Visible' } else { 'Collapsed' }) }
}
$win.FindName('NavPlay').Add_Checked({ Show-Page 'PagePlay' })
$win.FindName('NavGraphics').Add_Checked({ Show-Page 'PageGraphics'; Update-GraphicsPage })
$win.FindName('NavFixes').Add_Checked({ Show-Page 'PageFixes' })
$win.FindName('NavAbout').Add_Checked({ Show-Page 'PageAbout' })
$win.FindName('NavGuide').Add_Checked({ Show-Page 'PageGuide' })

# logo e icone (bin\assets). Sem os arquivos, o launcher abre igual, so sem a imagem.
function Read-Image([string]$path) {
    if (-not (Test-Path $path)) { return $null }
    $b = New-Object Windows.Media.Imaging.BitmapImage
    $b.BeginInit(); $b.CacheOption = 'OnLoad'; $b.UriSource = [Uri]$path; $b.EndInit(); $b.Freeze(); $b
}
$logoImg = Read-Image (Join-Path $bin 'assets\logo.png')
if ($logoImg) { foreach ($n in 'LogoImg', 'WelcomeLogo', 'PrepLogo', 'UpdLogo') { $win.FindName($n).Source = $logoImg } }
# ETAPA 95: contato no Discord, nas abas Sobre e Orientacoes
foreach ($n in 'BtnDiscord', 'BtnDiscordGuide') {
    $win.FindName($n).Add_Click({
        try { [Windows.Clipboard]::SetText('https://github.com/GelattoGames/VICY67'); $this.Content = 'Copiado!' }
        catch { $this.Content = 'Tente de novo' }
    })
}
# ETAPA 98: convite permanente do servidor, no menu lateral e nas abas Sobre e Orientacoes
foreach ($n in 'BtnServer', 'BtnServerAbout', 'BtnServerGuide') { $win.FindName($n).Add_Click({ Start-Process $discordUrl }) }
# >>> SO-NO-ZIP
# ETAPA 93: Pix opcional, desde a ETAPA 106 na pagina propria. Some sozinho se faltar o pix.png. O QR (pix.png) e este codigo sao o mesmo "copia e cola", sem valor definido.
$pixCode = ''   # VICY67: sem Pix. Para ativar a pagina Apoie, ponha o codigo copia e cola aqui e o QR em bin\assets\pix.png
$pixImg = Read-Image (Join-Path $bin 'assets\pix.png')
if ($pixImg) { $win.FindName('PixImg').Source = $pixImg; $win.FindName('NavSupport').Visibility = 'Visible' }
$pages += 'PageSupport'
$win.FindName('NavSupport').Add_Checked({ Show-Page 'PageSupport' })
$win.FindName('BtnPix').Add_Click({
    try { [Windows.Clipboard]::SetText($pixCode); $this.Content = 'Código copiado!' }
    catch { $this.Content = 'Não copiou, tente de novo' }
})
# <<< SO-NO-ZIP
$win.AddHandler([Windows.Documents.Hyperlink]::RequestNavigateEvent, [Windows.Navigation.RequestNavigateEventHandler]{ param($s, $e) Start-Process $e.Uri.AbsoluteUri; $e.Handled = $true })
$iconFile = Join-Path $bin 'assets\icon.ico'
if (Test-Path $iconFile) { try { $win.Icon = [Windows.Media.Imaging.BitmapFrame]::Create([Uri]$iconFile) } catch {} }

# --- pasta do jogo (game-dir.txt, o mesmo arquivo que o configure.cmd escreve) ---
$gameDirFile = Join-Path $here 'game-dir.txt'
$gameExe = 'game_scarlett_master.exe'
function Get-GameDir {
    if (-not (Test-Path $gameDirFile)) { return $null }
    $d = (Get-Content $gameDirFile -TotalCount 1 -Encoding UTF8).Trim()
    if ($d -and (Test-Path (Join-Path $d $gameExe))) { $d } else { $null }
}
function Show-GameDir {
    $d = Get-GameDir
    if ($d) {
        $ui.GameDirText.Text = $d; $ui.GameDirText.ToolTip = $d
        $ui.Welcome.Visibility = 'Collapsed'; $ui.BtnPlay.IsEnabled = $true
    } else {
        $ui.GameDirText.Text = 'nenhuma pasta escolhida'
        $ui.Welcome.Visibility = 'Visible'; $ui.BtnPlay.IsEnabled = $false
    }
}
function Select-GameDir {
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = "Escolha a pasta raiz do jogo (a que tem o $gameExe)"
    $dlg.ShowNewFolderButton = $false
    $cur = Get-GameDir; if ($cur) { $dlg.SelectedPath = $cur }
    if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return $null }
    $pick = $dlg.SelectedPath
    if (Test-Path (Join-Path $pick $gameExe)) { return $pick }
    # aceita tambem a pasta logo acima, se so uma subpasta tiver o jogo
    $sub = @(Get-ChildItem $pick -Directory -ErrorAction SilentlyContinue | Where-Object { Test-Path (Join-Path $_.FullName $gameExe) })
    if ($sub.Count -eq 1) { return $sub[0].FullName }
    throw "Não achei o $gameExe em $pick. Escolha a pasta que tem esse arquivo."
}
function Invoke-GameDirPick([System.Windows.Controls.TextBlock]$msg) {
    try {
        $d = Select-GameDir
        if (-not $d) { return }
        $d = (Resolve-Path $d).Path
        Set-Content -Path $gameDirFile -Value $d -Encoding UTF8
        $msg.Text = ''; $ui.Status.Text = 'Pasta do jogo salva.'
        Show-GameDir
    } catch { $msg.Text = $_.Exception.Message }
}
$ui.BtnWelcome.Add_Click({ Invoke-GameDirPick $ui.WelcomeStatus })
$ui.BtnGameDir.Add_Click({
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de trocar a pasta.'; return }
    Invoke-GameDirPick $ui.Status
})
$multButtons = @($ui.MultPanel.Children)

# placa de video: o DLSS FG nativo precisa de RTX 40/50; o MFG Super Motion, de NVIDIA (feito para RTX 20/30)
# ETAPA 81: o fabricante vem do codigo do hardware (bin\placa.ps1), o mesmo que o launch.ps1 usa
. (Join-Path $bin 'placa.ps1')
$gpuList = @(Get-GpuList)
if ($env:VICY67_LAUNCHER_SNAPSHOT -and $env:VICY67_LAUNCHER_FAKE_GPU) {   # so para conferir o visual
    $gpuList = @($env:VICY67_LAUNCHER_FAKE_GPU -split ' / ' | ForEach-Object { [pscustomobject]@{ Name = $_; Id = 'PCI\VEN_' + $(if ($_ -match 'NVIDIA') { '10DE' } elseif ($_ -match 'AMD|Radeon') { '1002' } else { '8086' }) } })
}
$gpuPick = Select-Gpu $gpuList
$gpu = @{
    Name   = $gpuPick.Name
    Nvidia = $gpuPick.Vendor -eq 'nvidia'
    Amd    = $gpuPick.Vendor -eq 'amd'
    Rtx50  = $gpuPick.Name -match 'GeForce RTX\s*50[5-9]0'   # ETAPA 89: so as GeForce (Quadro RTX 5000 e RTX 5000 Ada nao sao serie 50)
    Rtx40  = $gpuPick.Name -match 'RTX\s*40\d\d'
    Gtx    = $gpuPick.Vendor -eq 'nvidia' -and $gpuPick.Name -match '\bGTX\b'   # ETAPA 91: sem DLSS
}
if (-not ($gpu.Rtx40 -or $gpu.Rtx50)) {
    $ui.ModeNative.IsEnabled = $false
    $ui.NativeHint.Text = "Para RTX 40/50, é a melhor opção possível: o Frame Generation nativo da placa, sem mods. Sua placa: $($gpu.Name)."
}
# ETAPA 89: serie 50 -> o DLSS FG nativo vem primeiro, recomendado e marcado. Vai ate 6x com o driver 595.97 ou mais novo
# (DLSS 4.5). Com driver antigo o nucleo baixa sozinho para o que a placa aceitar (4x).
$gpu.Driver = 0
if ($gpu.Rtx50) {
    $win.FindName('DlssBadge').Visibility = 'Collapsed'
    $win.FindName('NativeBadge').Visibility = 'Visible'
    $title = $win.FindName('OtherGenTitle'); $grid = $win.FindName('OtherGenGrid'); $box = $ui.ModeDlss.Parent
    $box.Children.Remove($title); $box.Children.Remove($grid)
    $at = $box.Children.IndexOf($ui.ModeDlss)
    $box.Children.Insert($at, $grid); $box.Children.Insert($at + 1, $title)
    $title.Margin = '0,12,0,8'
    $ui.NativeHint.Text = 'O Frame Generation da sua RTX 50, sem mods. A melhor opção para a sua placa, de 2x a 6x.'
    try {
        # "32.0.15.9597" -> 595.97
        $dv = [string](Get-CimInstance Win32_VideoController -ErrorAction Stop | Where-Object { $_.PNPDeviceID -like 'PCI\VEN_10DE*' } | Select-Object -First 1).DriverVersion
        if ($env:VICY67_LAUNCHER_SNAPSHOT -and $env:VICY67_LAUNCHER_FAKE_DRIVER) { $dv = $env:VICY67_LAUNCHER_FAKE_DRIVER }   # so para conferir o visual
        $n = $dv -replace '\D', ''
        if ($n.Length -ge 5) { $gpu.Driver = [int]$n.Substring($n.Length - 5) }
    } catch { }
}
# ETAPA 91: GTX nao tem DLSS -> o FSR 3 FG (2x) vem recomendado e marcado. O Super Motion continua clicavel para quem quiser testar.
if ($gpu.Gtx) {
    $win.FindName('DlssBadge').Visibility = 'Collapsed'
    $win.FindName('FsrBadge').Visibility = 'Visible'
    $win.FindName('GpuWarnTitle').Text = 'Placa GTX: sem suporte oficial'
    $win.FindName('GpuWarnText').Text = "Sua placa: $($gpu.Name). O VICY67 é feito para RTX, e o DLSS não existe nas GTX. Para tentar, use o FSR 3 FG, Series S e 1280x720. Há relatos de FPS baixo, interiores muito escuros e, em algumas GTX, jogo quase sem imagem."
    $win.FindName('GpuWarnMore').Visibility = 'Collapsed'
    $win.FindName('GpuWarn').Visibility = 'Visible'
}
if (-not $gpu.Nvidia) {
    $ui.ModeDlss.IsEnabled = $false
    $ui.ModeDlss.ToolTip = "O MFG Super Motion usa o DLSS da NVIDIA. Sua placa: $($gpu.Name)."
}
# ETAPA 74: o VODKA so da suporte a NVIDIA. Se o Windows nao disser o nome da placa, nao avisa.
$gpuUnsupported = [bool]$gpu.Name -and -not $gpu.Nvidia -and -not $gpu.Amd
# ETAPA 80: placa AMD abre o nucleo do Larp (bin\larp-amd\larp.exe) em vez do VODKA. Geradores: MVFG (ate 6x) e FSR (2x).
if ($gpu.Amd) {
    $win.FindName('GpuWarnTitle').Text = 'Placa AMD: o jogo abre com o núcleo do Larp (em teste)'
    $win.FindName('GpuWarnText').Text = "Sua placa: $($gpu.Name). O VODKA só funciona em NVIDIA, então o launcher usa o Larp, que tem suporte a AMD. Os saves são os mesmos. Algumas placas AMD ainda podem ter crashes."
    $win.FindName('GpuWarnMore').Visibility = 'Collapsed'
    $win.FindName('GpuWarn').Visibility = 'Visible'
    foreach ($n in 'ModeDlss', 'PresetBox', 'OtherGenTitle', 'ModeNative') { $win.FindName($n).Visibility = 'Collapsed' }
    $ui.ModeMvfg.Visibility = 'Visible'
    if (Test-Path (Join-Path $bin 'larp-amd\xess\libxess_fg.dll')) { $ui.ModeXess.Visibility = 'Visible'; $win.FindName('MvfgBadge').Visibility = 'Collapsed'; $win.FindName('OtherGenGrid').Columns = 3 }   # ETAPA 102: XeSS FG (Intel), no nucleo AMD 4.7.3
    $win.FindName("PlayHint").Text = "Escolha como jogar e clique em JOGAR. O F10 dentro do jogo ajusta o resto na hora."
}
if ($gpuUnsupported) {
    $win.FindName('GpuWarnText').Text = "Sua placa: $($gpu.Name). O VICY67 é para NVIDIA RTX e, em teste, AMD. Em outras placas o jogo costuma fechar sozinho ao compilar os shaders, com qualquer gerador de quadros."
    $win.FindName('GpuWarn').Visibility = 'Visible'
}

function Get-Mode { if ($ui.ModeDlss.IsChecked) { 'dlss' } elseif ($ui.ModeNative.IsChecked) { 'native' } elseif ($ui.ModeFsr.IsChecked) { 'fsr' } elseif ($ui.ModeXess.IsChecked) { 'xess' } else { 'mvfg' } }
function Get-Mult { ($multButtons | Where-Object { $_.IsChecked } | Select-Object -First 1).Tag }

function Update-Ui {
    $mode = Get-Mode
    $ui.PresetBox.IsEnabled = ($mode -eq 'dlss')
    $ui.PresetBox.Opacity = if ($mode -eq 'dlss') { 1 } else { 0.4 }
    foreach ($b in $multButtons) {
        $only2x = ($mode -in 'fsr', 'xess') -or ($mode -eq 'native' -and -not $gpu.Rtx50)
        if ($gpu.Amd) { $win.FindName('Mult4Badge').Visibility = $(if ($only2x) { 'Collapsed' } else { 'Visible' }) }   # ETAPA 103: no XeSS e no FSR so existe 2x
        $b.IsEnabled = (-not $only2x -or $b.Tag -eq '2x')
        if ($only2x -and $b.Tag -eq '2x') { $b.IsChecked = $true }
        # 5x e 6x: MFG Super Motion, MVFG na AMD e, desde a ETAPA 89, o DLSS FG nativo da RTX 50
        if ($mode -ne 'dlss' -and -not ($gpu.Rtx50 -and $mode -eq 'native') -and -not ($gpu.Amd -and $mode -eq 'mvfg') -and ($b.Tag -eq '5x' -or $b.Tag -eq '6x')) {
            $b.IsEnabled = $false
            if ($b.IsChecked) { ($multButtons | Where-Object { $_.Tag -eq $(if ($only2x) { '2x' } else { '4x' }) }).IsChecked = $true }
        }
    }
    # ETAPA 104: desligada, o gerador e o multiplicador ficam guardados, so apagados
    $fgOn = -not $ui.FgOff.IsChecked
    $ui.GenBox.IsEnabled = $fgOn; $ui.MultPanel.IsEnabled = $fgOn
    if (-not $fgOn) { $ui.MultHint.Text = 'Geração de quadros desligada: só os quadros reais do jogo, com a menor latência.'; return }
    $ui.MultHint.Text = switch ($mode) {
        'fsr'  { 'O FSR gera só 1 quadro a cada quadro do jogo: fica em 2x.' }
        'xess' { 'O XeSS fica em 2x nas placas AMD: é o limite da própria Intel. Para 3x a 6x, use o MVFG.' }
        'native' { if ($gpu.Rtx50 -and $gpu.Driver -gt 0 -and $gpu.Driver -lt 59597) { "5x e 6x precisam do driver NVIDIA 595.97 ou mais novo. O seu é o $([int][math]::Floor($gpu.Driver / 100)).$('{0:00}' -f ($gpu.Driver % 100)): o jogo fica em até 4x." } elseif ($gpu.Rtx50) { 'RTX 50: de 2x a 6x. Quanto menos, mais limpa a imagem gerada e menor a latência.' } else { 'RTX 40: o DLSS FG nativo gera 1 quadro por quadro (2x).' } }
        'dlss' { 'Até 6x no MFG Super Motion. Quanto menos, mais limpa a imagem gerada e menor a latência.' }
        default { 'Até 6x no MVFG. Quanto menos, mais limpa a imagem gerada e menor a latência.' }
    }
}

# estado inicial
# ETAPA 89: na serie 50 o padrao e o nativo. Quem ja tinha escolhido antes passa uma vez; depois vale a escolha da pessoa.
if ($gpu.Rtx50 -and -not $state.rtx50_native) { $state.mode = 'native'; $state.rtx50_native = $true }
# ETAPA 91: nas GTX, o FSR; tambem passa uma vez so
if ($gpu.Gtx -and -not $state.gtx_fsr) { $state.mode = 'fsr'; $state.gtx_fsr = $true }
switch ($state.mode) { 'mvfg' { $ui.ModeDlss.IsChecked = $true } 'fsr' { $ui.ModeFsr.IsChecked = $true } 'native' { $ui.ModeNative.IsChecked = $true } default { $ui.ModeDlss.IsChecked = $true } }
if (-not $ui.ModeNative.IsEnabled -and $ui.ModeNative.IsChecked) { $ui.ModeDlss.IsChecked = $true }
if (-not $ui.ModeDlss.IsEnabled -and $ui.ModeDlss.IsChecked) { if ($gpu.Amd) { if ($state.mode -ne 'mvfg' -and $ui.ModeXess.Visibility -eq 'Visible') { $ui.ModeXess.IsChecked = $true } else { $ui.ModeMvfg.IsChecked = $true } } else { $ui.ModeFsr.IsChecked = $true } }
if ($state.mode -eq 'xess' -and $ui.ModeXess.Visibility -eq 'Visible') { $ui.ModeXess.IsChecked = $true }
if ($state.preset -eq 'A') { $ui.PresetA.IsChecked = $true } else { $ui.PresetC.IsChecked = $true }
if ($state.console -eq 'X') { $ui.ConX.IsChecked = $true } else { $ui.ConS.IsChecked = $true }
($multButtons | Where-Object { $_.Tag -eq $state.mult } | Select-Object -First 1 | ForEach-Object { $_.IsChecked = $true })
if (-not (Get-Mult)) { $multButtons[2].IsChecked = $true }   # 4x, o recomendado
foreach ($r in @($ui.ModeDlss, $ui.ModeNative, $ui.ModeMvfg, $ui.ModeXess, $ui.ModeFsr, $ui.FgOn, $ui.FgOff)) { $r.Add_Checked({ Update-Ui }) }
if ($state.fg -eq 'off') { $ui.FgOff.IsChecked = $true }   # ETAPA 104
Update-Ui
Show-GameDir
if ($env:VICY67_LAUNCHER_PAGE -eq 'fixes') { $win.FindName('NavFixes').IsChecked = $true }   # so para conferir o visual
if ($env:VICY67_LAUNCHER_PAGE -eq 'about') { $win.FindName('NavAbout').IsChecked = $true }   # so para conferir o visual
if ($env:VICY67_LAUNCHER_PAGE -eq 'guidefim') { $win.FindName('NavGuide').IsChecked = $true; $win.FindName('PageGuide').ScrollToEnd() }   # so para conferir o visual
# >>> SO-NO-ZIP
if ($env:VICY67_LAUNCHER_PAGE -eq 'pix') { $win.FindName('NavSupport').IsChecked = $true }   # so para conferir o visual
# <<< SO-NO-ZIP
if ($env:VICY67_LAUNCHER_FORCE_WELCOME) { $ui.Welcome.Visibility = 'Visible' }   # so para conferir o visual

# ETAPA 66: orientacao do arquivo de paginacao. A janela so aparece na primeira vez; depois fica na aba Orientacoes.
function Get-PagefileText {
    try {
        $use = @(Get-CimInstance Win32_PageFileUsage -ErrorAction Stop | ForEach-Object { $_.Name.Substring(0, 2).ToUpper() } | Sort-Object -Unique)
        if ($use.Count -eq 0) { return 'No seu PC: o arquivo de paginação está desligado. Ligue no C: seguindo os passos abaixo.' }
        $drv = $use -join ', '
        if ($use.Count -eq 1 -and $use[0] -eq 'C:') { return 'No seu PC: o arquivo de paginação já está só no C:. Tudo certo.' }
        if ($use -contains 'C:') { return "No seu PC: o arquivo de paginação está em $drv. O ideal é deixar só no C:." }
        return "No seu PC: o arquivo de paginação está em $drv, fora do C:. Recomendado trocar seguindo os passos abaixo."
    } catch { return '' }
}
$pfText = Get-PagefileText
$win.FindName('GuidePagefile').Text = $pfText; $win.FindName('GuidePagefilePop').Text = $pfText
$guide = $win.FindName('Guide')
if (-not $state.guide_seen) { $guide.Visibility = 'Visible' }
if ($env:VICY67_LAUNCHER_SNAPSHOT) { $guide.Visibility = $(if ($env:VICY67_LAUNCHER_FORCE_GUIDE) { 'Visible' } else { 'Collapsed' }) }   # so para conferir o visual
$hideGuide = {
    $guide.Visibility = 'Collapsed'
    if (-not $state.guide_seen) { $state.guide_seen = $true; try { $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8 } catch {} }
}
$win.FindName('BtnGuideOk').Add_Click({ & $hideGuide })
$win.FindName('BtnGuideAll').Add_Click({ & $hideGuide; $win.FindName('NavGuide').IsChecked = $true })

if ($env:VICY67_LAUNCHER_PAGE -eq 'guide') { $win.FindName('NavGuide').IsChecked = $true }   # so para conferir o visual

function Set-IniValue([string]$path, [string]$key, [string]$value, [string]$sep) {
    $text = [IO.File]::ReadAllText($path)
    $pattern = '(?m)^' + [regex]::Escape($key) + '\s*=[^\r\n]*'
    if (-not [regex]::IsMatch($text, $pattern)) { throw "$key não encontrado em $path" }
    $text = [regex]::Replace($text, $pattern, "$key$sep$value")
    [IO.File]::WriteAllText($path, $text)
}

function Test-GameOpen { [bool](Get-Process vodka, larp -ErrorAction SilentlyContinue) }

# --- ETAPA 44: pagina Graficos Avancados ---
# bin\graficos-avancados.txt: secao|chave|nome|valor1;valor2;...|descricao (tirado do codigo do VODKA).
# Grava no data\7952987A\settings.ini a chave da secao certa; a que nao existir e acrescentada no fim da secao.
$graphicsFile = Join-Path $bin 'graficos-avancados.txt'
$valueNames = @{ 'default' = 'padrão do jogo'; 'off' = 'desligado'; 'on' = 'ligado'; 'native' = 'nativo'; 'quality' = 'qualidade'
    'balanced' = 'equilibrado'; 'performance' = 'desempenho'; 'ultra performance' = 'ultra desempenho'; 'ultra quality' = 'ultra qualidade'
    'low' = 'baixo'; 'medium' = 'médio'; 'high' = 'alto'; 'ultra' = 'ultra'; 'full' = 'completo'; 'borderless' = 'sem bordas'
    'windowed' = 'janela'; '1 level down' = '1 nível abaixo'; '2 levels down' = '2 níveis abaixo'; 'dlss' = 'DLSS'; 'fsr' = 'FSR'
    'xess' = 'XeSS'; 'rcas' = 'RCAS'; 'cas' = 'CAS'; 'boost' = 'boost' }
# ETAPA 80: opcoes que so o VODKA tem (nao aparecem com placa AMD, que usa o Larp)
$vodkaOnly = 'aim_vignette', 'crowd_density', 'display_mode', 'draw_scale', 'ray_reconstruction', 'traffic_density', 'upscaler_sharpener'
function Get-ValueName([string]$v) { if ($valueNames.ContainsKey($v)) { $valueNames[$v] } else { $v } }

function Read-IniValues([string]$path) {
    $out = @{}; $sec = ''
    if (-not (Test-Path $path)) { return $out }
    foreach ($line in [IO.File]::ReadAllLines($path)) {
        if ($line -match '^\s*\[([^\]]+)\]') { $sec = $Matches[1].Trim(); continue }
        if ($line -match '^\s*([A-Za-z0-9_]+)\s*=\s*(.*?)\s*$') { $out["$sec|$($Matches[1])"] = $Matches[2] }
    }
    $out
}

function Set-IniKey([string]$path, [string]$section, [string]$key, [string]$value) {
    $lines = New-Object System.Collections.Generic.List[string]
    if (Test-Path $path) { [IO.File]::ReadAllLines($path) | ForEach-Object { $lines.Add($_) } }
    $sec = ''; $secEnd = -1; $found = $false
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^\s*\[([^\]]+)\]') { $sec = $Matches[1].Trim(); if ($sec -eq $section) { $secEnd = $i }; continue }
        if ($sec -eq $section) {
            if ($lines[$i] -match ('^\s*' + [regex]::Escape($key) + '\s*=')) { $lines[$i] = "$key = $value"; $found = $true; break }
            if ($lines[$i].Trim()) { $secEnd = $i }
        }
    }
    if (-not $found) {
        if ($secEnd -lt 0) { $lines.Add(''); $lines.Add("[$section]"); $lines.Add(''); $lines.Add("$key = $value") }
        else { $lines.Insert($secEnd + 1, ''); $lines.Insert($secEnd + 2, "$key = $value") }
    }
    [IO.File]::WriteAllText($path, (($lines -join "`r`n") + "`r`n"))
}

# ETAPA 45: cada opcao numa categoria (a ordem da lista e a ordem na tela)
$graphicsCategories = @(
    @('video',  'VÍDEO E TELA',              'Resolução, janela, HDR e limite de FPS.', 'Vídeo e tela'),
    @('upscale','UPSCALE E NITIDEZ',         'DLSS/FSR, modo do upscaler, nitidez e anti-aliasing.', 'Upscale e nitidez'),
    @('perf',   'DESEMPENHO E LATÊNCIA',     'Reflex, memória de vídeo, distância de desenho e densidade.', 'Desempenho e latência'),
    @('camera', 'CÂMERA E EFEITOS DE TELA',  'Primeira pessoa, desfoques, vinhetas e lens flare.', 'Câmera e efeitos'),
    @('light',  'ILUMINAÇÃO',                'Iluminação global, volumétricos e oclusão.', 'Iluminação'),
    @('shadow', 'SOMBRAS',                   'Sombras do sol, das luzes e da vegetação.', 'Sombras'),
    @('rt',     'RAY TRACING',               'Sombras com ray tracing e a estrutura RT.', 'Ray tracing'),
    @('texture','TEXTURAS',                  'Qualidade e distância das texturas.', 'Texturas'),
    @('detail', 'DETALHES E DISTÂNCIA',      'Objetos, vegetação, veículos e superfícies.', 'Detalhes e distância'),
    @('water',  'REFLEXOS E ÁGUA',           'Espelhos, reflexos e a água.', 'Reflexos e água'),
    @('people', 'PERSONAGENS E PARTÍCULAS',  'Pelo, cabelo e partículas.', 'Personagens e partículas'),
    @('other',  'OUTROS',                    '', 'Outros')
)
function Get-GraphicsCategory([string]$k) {
    switch -regex ($k) {
        '^(resolution|display_mode|hdr|frame_rate|sync_interval|desired_fps|gamma)$' { return 'video' }
        '^(upscaler.*|ray_reconstruction|scaling_mode|taa|sharpen_intensity|manual_mip_bias|map_msaa)$' { return 'upscale' }
        '^(reflex|texture_detail|draw_scale|crowd_density|traffic_density|async_compute_enabled|transfer_queues_enabled|vrs_enabled|graphics_quality_preset)$' { return 'perf' }
        '^(first_person|depth_of_field|vignette|aim_vignette|dark_edges|heat_haze|motion_blur.*|lens_flares.*)$' { return 'camera' }
        '^(rt_.*|bvh_quality)$' { return 'rt' }
        'shadow' { return 'shadow' }
        '^(global_illumination_quality|lighting_quality|volumetrics.*|subsurface_scatter_quality|alpha_transmission|timecycle_quality|ssro_sample_count)$' { return 'light' }
        '^(water_.*|mirror_quality|reflection_quality)$' { return 'water' }
        '^(texture_.*|tex_lod_.*|decoration_resolution_shift|max_tex_upgrades_per_frame|.*_max_texture_quality)$' { return 'texture' }
        '^(particle_quality|fur_display_quality|hair_.*)$' { return 'people' }
        '^(lod_scale|grass_lod|small_cull_threshold|tessellation|tree_.*|imposter_quality|vehicle_.*|pom_quality|decal_quality|deepsurface_quality|damage_models_enabled)$' { return 'detail' }
        default { return 'other' }
    }
}

$script:graphicsBuilt = $false
$script:graphicsTab = 'video'
function Update-GraphicsPage {
    # ETAPA 46: abas horizontais por categoria; a lista mostra so a aba escolhida
    $tabs = $win.FindName('GraphicsTabs')
    if (-not $script:graphicsBuilt) {
        $tabs.Children.Clear()
        foreach ($cat in $graphicsCategories) {
            if ($cat[0] -eq 'other') { continue }
            $rb = New-Object Windows.Controls.RadioButton -Property @{ GroupName = 'gtab'; Style = $win.FindResource('Pill'); Tag = $cat[0]; Margin = '0,0,8,8' }
            $rb.Content = New-Object Windows.Controls.TextBlock -Property @{ Text = $cat[3]; FontWeight = 'SemiBold'; FontSize = 13 }
            if ($cat[0] -eq $script:graphicsTab) { $rb.IsChecked = $true }
            $rb.Add_Checked({ param($s, $e) $script:graphicsTab = $s.Tag; Update-GraphicsPage })
            $tabs.Children.Add($rb) | Out-Null
        }
        $script:graphicsBuilt = $true
    }
    $list = $win.FindName('GraphicsList'); $list.Children.Clear()
    $win.FindName('GraphicsScroll').ScrollToTop()
    if (-not (Test-Path $graphicsFile)) { $list.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = 'Falta o bin\graficos-avancados.txt.'; Foreground = '#FF6B6B' })) | Out-Null; return }
    $values = Read-IniValues $settingsIni
    $cat = $graphicsCategories | Where-Object { $_[0] -eq $script:graphicsTab } | Select-Object -First 1
    if ($cat -and $cat[2]) { $list.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $cat[2]; FontSize = 12; Foreground = '#85779A'; Margin = '2,0,0,10' })) | Out-Null }
    foreach ($row in [IO.File]::ReadAllLines($graphicsFile, [Text.Encoding]::UTF8)) {
        $f = $row -split '\|', 5; if ($f.Count -lt 5) { continue }
        if ((Get-GraphicsCategory $f[1]) -ne $script:graphicsTab) { continue }
        $sec, $key, $label, $choiceText, $about = $f
        if ($gpu.Amd -and $key -in $vodkaOnly) { continue }
        $opts = @('default') + @($choiceText -split ';' | Where-Object { $_ })
        $cur = $values["$sec|$key"]; if (-not $cur) { $cur = 'default' }
        if ($opts -notcontains $cur) { $opts += $cur }

        $card = New-Object Windows.Controls.Border -Property @{ Background = '#120C19'; BorderBrush = '#2C1E3A'; BorderThickness = 1; CornerRadius = 8; Padding = '14,10'; Margin = '0,0,0,6' }
        $g = New-Object Windows.Controls.Grid
        $c0 = New-Object Windows.Controls.ColumnDefinition; $c0.Width = '*'
        $c1 = New-Object Windows.Controls.ColumnDefinition; $c1.Width = 'Auto'
        $g.ColumnDefinitions.Add($c0); $g.ColumnDefinitions.Add($c1)
        $txt = New-Object Windows.Controls.StackPanel -Property @{ Margin = '0,0,14,0' }
        $nameRow = New-Object Windows.Controls.WrapPanel
        $nameRow.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $label; FontSize = 14; FontWeight = 'SemiBold'; Foreground = '#F7F2FA'; Margin = '0,0,8,0' })) | Out-Null
        if ($sec -eq 'untested') {
            $tag = New-Object Windows.Controls.Border -Property @{ BorderBrush = '#6E2266'; BorderThickness = 1; CornerRadius = 4; Padding = '5,0'; VerticalAlignment = 'Center'; ToolTip = 'O jogo lê esta opção, mas o efeito dela neste port não foi confirmado.' }
            $tag.Child = New-Object Windows.Controls.TextBlock -Property @{ Text = 'NÃO TESTADO'; FontSize = 9.5; FontWeight = 'Bold'; Foreground = '#B3A6C2' }
            $nameRow.Children.Add($tag) | Out-Null
        }
        $txt.Children.Add($nameRow) | Out-Null
        $txt.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $about; FontSize = 12; Foreground = '#B3A6C2'; TextWrapping = 'Wrap'; Margin = '0,2,0,0' })) | Out-Null
        $g.Children.Add($txt) | Out-Null

        if ($key -eq 'resolution') {
            # ETAPA 100: todas as resolucoes a vista, cada uma num botao
            $sizes = New-Object Windows.Controls.WrapPanel -Property @{ Margin = '0,10,0,0' }
            $info = @{ Sec = $sec; Key = $key; Label = $label }
            foreach ($o in $opts) {
                $name = $sizeNames[$o]; if (-not $name) { $name = $o }
                $sub = $(if ($o -eq 'default') { 'do jogo' } elseif ($name -eq $o) { 'personalizada' } else { $o })
                $rb = New-Object Windows.Controls.RadioButton -Property @{ GroupName = 'gres'; Style = $win.FindResource('Pill'); Tag = @($info, $o); Margin = '0,0,8,0'; MinWidth = 96 }
                $sp = New-Object Windows.Controls.StackPanel
                $sp.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $name; FontWeight = 'SemiBold'; FontSize = 13; HorizontalAlignment = 'Center' })) | Out-Null
                $sp.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $sub; FontSize = 11; Foreground = '#B3A6C2'; HorizontalAlignment = 'Center' })) | Out-Null
                $rb.Content = $sp
                if ($o -eq $cur) { $rb.IsChecked = $true }
                $rb.Add_Checked({ param($s, $e) Set-GraphicsResolution $s.Tag[0] $s.Tag[1] })
                $sizes.Children.Add($rb) | Out-Null
            }
            $txt.Children.Add($sizes) | Out-Null
            $txt.Margin = '0'
            $card.Child = $g
            $list.Children.Add($card) | Out-Null
            continue
        }
        $pick = New-Object Windows.Controls.StackPanel -Property @{ Orientation = 'Horizontal'; VerticalAlignment = 'Center' }
        [Windows.Controls.Grid]::SetColumn($pick, 1)
        $prev = New-Object Windows.Controls.Button -Property @{ Content = '‹'; Width = 34; FontSize = 16; Style = $win.FindResource('Btn'); Padding = '0' }
        $val = New-Object Windows.Controls.TextBlock -Property @{ Width = 150; TextAlignment = 'Center'; VerticalAlignment = 'Center'; FontSize = 13; FontWeight = 'SemiBold' }
        $next = New-Object Windows.Controls.Button -Property @{ Content = '›'; Width = 34; FontSize = 16; Style = $win.FindResource('Btn'); Padding = '0' }
        $info = @{ Sec = $sec; Key = $key; Label = $label; Opts = $opts; Index = [array]::IndexOf($opts, $cur); Val = $val }
        $val.Text = Get-ValueName $cur
        $val.Foreground = $(if ($cur -eq 'default') { '#B3A6C2' } else { '#FF8FD6' })
        $prev.Tag = @($info, -1); $next.Tag = @($info, 1)
        foreach ($b in $prev, $next) { $b.Add_Click({ param($s, $e) Step-GraphicsValue $s.Tag[0] $s.Tag[1] }) }
        $pick.Children.Add($prev) | Out-Null; $pick.Children.Add($val) | Out-Null; $pick.Children.Add($next) | Out-Null
        $g.Children.Add($pick) | Out-Null
        $card.Child = $g
        $list.Children.Add($card) | Out-Null
    }
}

# ETAPA 100
$sizeNames = @{ 'default' = 'Padrão'; '1280x720' = '720p'; '1664x936' = '936p'; '1920x1080' = '1080p'; '2560x1440' = '2K'; '3840x2160' = '4K' }
function Set-GraphicsResolution($info, [string]$v) {
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de mudar a resolução aqui (ou use o F10 dentro do jogo).'; Update-GraphicsPage; return }
    try {
        Set-IniKey $settingsIni $info.Sec $info.Key $v
        $ui.Status.Text = "Salvo: $($info.Label) = $(if ($v -eq 'default') { 'padrão do jogo' } else { $v })"
    } catch { $ui.Status.Text = "Não deu para salvar: $($_.Exception.Message)" }
}

function Step-GraphicsValue($info, [int]$dir) {
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de mudar os gráficos aqui (ou use o F10 dentro do jogo).'; return }
    $n = $info.Opts.Count
    $info.Index = ($info.Index + $dir + $n) % $n
    $v = $info.Opts[$info.Index]
    try {
        Set-IniKey $settingsIni $info.Sec $info.Key $v
        $info.Val.Text = Get-ValueName $v
        $info.Val.Foreground = $(if ($v -eq 'default') { '#B3A6C2' } else { '#FF8FD6' })
        $ui.Status.Text = "Salvo: $($info.Label) = $(Get-ValueName $v)"
    } catch { $ui.Status.Text = "Não deu para salvar: $($_.Exception.Message)" }
}

function Get-HagsState {
    # ETAPA 32: pergunta ao driver (D3DKMT, WDDM 2.7) se o Agendamento de GPU esta ligado de verdade.
    # So o registro (HwSchMode) dava falso "desligado" quando o valor nao existe (ligado por padrao no Windows 11).
    # 'on' | 'off' | 'reboot' (ligado nas configuracoes, falta reiniciar) | 'unknown'
    $reg = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' -Name HwSchMode -ErrorAction SilentlyContinue).HwSchMode
    $live = $null
    try {
        if (-not ('Vicy67Hags' -as [type])) {
            Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class Vicy67Hags {
    [StructLayout(LayoutKind.Sequential)] struct ADAPTERINFO { public uint hAdapter; public uint LuidLow; public int LuidHigh; public uint NumOfSources; public int Precise; }
    [StructLayout(LayoutKind.Sequential)] struct ENUM2 { public uint NumAdapters; public IntPtr pAdapters; }
    [StructLayout(LayoutKind.Sequential)] struct QUERY { public uint hAdapter; public int Type; public IntPtr pData; public uint Size; }
    [StructLayout(LayoutKind.Sequential)] struct CLOSE { public uint hAdapter; }
    [DllImport("gdi32.dll")] static extern int D3DKMTEnumAdapters2(ref ENUM2 e);
    [DllImport("gdi32.dll")] static extern int D3DKMTQueryAdapterInfo(ref QUERY q);
    [DllImport("gdi32.dll")] static extern int D3DKMTCloseAdapter(ref CLOSE c);
    // -1: nenhum adaptador respondeu; 0: suportado e desligado; 1: ligado
    public static int Query() {
        ENUM2 e = new ENUM2();
        if (D3DKMTEnumAdapters2(ref e) != 0 || e.NumAdapters == 0) return -1;
        int sz = Marshal.SizeOf(typeof(ADAPTERINFO));
        e.pAdapters = Marshal.AllocHGlobal(sz * (int)e.NumAdapters);
        int result = -1;
        try {
            if (D3DKMTEnumAdapters2(ref e) != 0) return -1;
            IntPtr caps = Marshal.AllocHGlobal(4);
            try {
                for (int i = 0; i < e.NumAdapters; i++) {
                    ADAPTERINFO a = (ADAPTERINFO)Marshal.PtrToStructure(new IntPtr(e.pAdapters.ToInt64() + i * sz), typeof(ADAPTERINFO));
                    Marshal.WriteInt32(caps, 0);
                    QUERY q = new QUERY(); q.hAdapter = a.hAdapter; q.Type = 70; q.pData = caps; q.Size = 4;   // KMTQAITYPE_WDDM_2_7_CAPS
                    if (D3DKMTQueryAdapterInfo(ref q) == 0) {
                        int v = Marshal.ReadInt32(caps);
                        if ((v & 1) != 0) { if ((v & 2) != 0) result = 1; else if (result < 0) result = 0; }   // HwSchSupported, HwSchEnabled
                    }
                    CLOSE c = new CLOSE(); c.hAdapter = a.hAdapter; D3DKMTCloseAdapter(ref c);
                }
            } finally { Marshal.FreeHGlobal(caps); }
        } finally { Marshal.FreeHGlobal(e.pAdapters); }
        return result;
    }
}
'@
        }
        $live = [Vicy67Hags]::Query()
    } catch { $live = $null }
    if ($env:VICY67_LAUNCHER_FAKE_HAGS) { return $env:VICY67_LAUNCHER_FAKE_HAGS }   # so para testar os avisos
    if ($live -eq 1) { return 'on' }
    if ($live -eq 0) { if ($reg -eq 2) { return 'reboot' } else { return 'off' } }
    # o driver nao respondeu: so o registro decide, e so 1 (desligado de proposito) conta como desligado
    if ($reg -eq 2) { return 'on' }
    if ($reg -eq 1) { return 'off' }
    return 'unknown'
}

# --- VICY67: prepara os shaders antes de abrir o jogo, como o launcher do VODKA ---
# Roda o launch.ps1 -PrepareOnly escondido (mesmas variaveis do jogo, mesmo cache) e le o progresso de logs\shaders.log.
# Terminou: abre o jogo com -SkipPrepare. O modo (Completo/Rapido/Desligado) fica em prepare_shaders no options.ini.
# O botao "Preparar shaders" do rodape so prepara (como o Prepare Shaders do VODKA) e volta para o launcher.
$prepLog = Join-Path $here 'logs\shaders.log'
$optionsIni = Join-Path $here 'options.ini'
$script:prep = $null; $script:gameArgs = $null; $script:launching = $false; $script:prepClock = $null; $script:prepOnly = $false
$prepTimer = New-Object Windows.Threading.DispatcherTimer
$prepTimer.Interval = [TimeSpan]::FromMilliseconds(500)

function Get-PrepMode {
    if (-not (Test-Path $optionsIni)) { return 'full' }
    $l = Get-Content $optionsIni | Where-Object { $_ -match '^\s*prepare_shaders\s*=' } | Select-Object -Last 1
    if ($l -match '=\s*(off|fast)\b') { $Matches[1] } else { 'full' }   # 'on' das versoes antigas = full
}
$prepHints = @{
    full = 'Compila os shaders e as pipelines antes de abrir o jogo, como o padrão do VODKA. Na primeira vez demora bastante; depois confere o cache e abre rápido, quase sem engasgos.'
    fast = 'Só traduz os shaders: prepara bem mais rápido, mas o jogo ainda monta as pipelines enquanto você joga (alguns engasgos no começo).'
    off  = 'Abre o jogo direto, sem preparar. Os shaders são compilados enquanto você joga, com mais engasgos. O botão Preparar shaders continua funcionando.'
}
function Set-PrepMode([string]$m) {
    $ui.PrepHint.Text = $prepHints[$m]
    try {
        if ((Test-Path $optionsIni) -and (Select-String -LiteralPath $optionsIni -Pattern '^prepare_shaders\s*=' -Quiet)) { Set-IniValue $optionsIni 'prepare_shaders' $m ' = ' }
        else { Add-Content -LiteralPath $optionsIni "`r`nprepare_shaders = $m" }
    } catch { $ui.Status.Text = "Erro ao salvar o modo dos shaders: $($_.Exception.Message)" }
}
switch (Get-PrepMode) { 'off' { $ui.PrepOff.IsChecked = $true } 'fast' { $ui.PrepFast.IsChecked = $true } default { $ui.PrepFull.IsChecked = $true } }
$ui.PrepHint.Text = $prepHints[(Get-PrepMode)]
$ui.PrepFull.Add_Checked({ Set-PrepMode 'full' })
$ui.PrepFast.Add_Checked({ Set-PrepMode 'fast' })
$ui.PrepOff.Add_Checked({ Set-PrepMode 'off' })
function Stop-PrepProcess {
    $prepTimer.Stop()
    if ($script:prep -and -not $script:prep.HasExited) {
        # o launch.ps1 abriu o vodka.exe/larp.exe: fecha a arvore inteira
        & taskkill.exe /PID $script:prep.Id /T /F 2>$null | Out-Null
    }
    $script:prep = $null
}
function Start-GameNow {
    Stop-PrepProcess
    $script:launching = $true
    Start-Process powershell -ArgumentList ($script:gameArgs + '-SkipPrepare') -WorkingDirectory $here -WindowStyle Minimized
    $win.Close()
}
function Read-PrepProgress {
    try {
        $fs = [IO.File]::Open($prepLog, 'Open', 'Read', 'ReadWrite')
        try { $text = (New-Object IO.StreamReader($fs)).ReadToEnd() } finally { $fs.Close() }
    } catch { return $null }
    $m = [regex]::Matches($text, 'PROGRESS (\d+)/(\d+)')
    if ($m.Count) { $g = $m[$m.Count - 1].Groups; return @([int]$g[1].Value, [int]$g[2].Value) }
    if ($text -match 'scanning for shaders') { return @(0, 0) }
    $null
}
function Start-Prep($argList, [switch]$Only) {
    $script:gameArgs = $argList; $script:prepOnly = [bool]$Only
    $mode = Get-PrepMode
    if (-not $Only -and $mode -eq 'off') { Start-GameNow; return }
    if ($mode -eq 'off') { $mode = 'full' }   # o botao Preparar shaders prepara mesmo com o modo Desligado
    New-Item -ItemType Directory -Force (Split-Path $prepLog) | Out-Null
    Remove-Item -LiteralPath $prepLog -ErrorAction SilentlyContinue
    $ui.PrepBar.IsIndeterminate = $true; $ui.PrepText.Text = 'Iniciando...'; $ui.PrepTime.Text = ''
    $how = if ($mode -eq 'fast') { 'Modo rápido: só traduz os shaders.' } else { 'Modo completo: shaders e pipelines.' }
    if ($Only) {
        $ui.PrepDesc.Text = "$how Pode jogar depois: o que ficar pronto já vale. Na primeira vez pode levar bastante tempo; depois só confere o cache."
        $ui.BtnPrepSkip.Visibility = 'Collapsed'; $ui.BtnPrepCancel.Content = 'Parar'
    } else {
        $ui.PrepDesc.Text = "$how Compilando antes de abrir o jogo, para não engasgar enquanto você joga. Na primeira vez pode levar bastante tempo; depois só confere o cache e abre rápido."
        $ui.BtnPrepSkip.Visibility = 'Visible'; $ui.BtnPrepCancel.Content = 'Cancelar'
    }
    $ui.Prep.Visibility = 'Visible'; $ui.BtnPlay.IsEnabled = $false; $ui.BtnPrepare.IsEnabled = $false
    $script:prepClock = [Diagnostics.Stopwatch]::StartNew()
    $script:prep = Start-Process powershell -ArgumentList ($argList + '-PrepareOnly' + '-PrepMode' + $mode) -WorkingDirectory $here -WindowStyle Hidden -PassThru
    $null = $script:prep.Handle   # guarda o handle para ler o ExitCode no fim
    $prepTimer.Start()
}
function Close-Prep([string]$msg) {
    Stop-PrepProcess
    $ui.Prep.Visibility = 'Collapsed'; $ui.BtnPlay.IsEnabled = $true; $ui.BtnPrepare.IsEnabled = $true
    $ui.Status.Text = $msg
}
$prepTimer.Add_Tick({
    $e = $script:prepClock.Elapsed
    $ui.PrepTime.Text = '{0:00}:{1:00}' -f [int][math]::Floor($e.TotalMinutes), $e.Seconds
    $pr = Read-PrepProgress
    if ($pr -and $pr[1] -gt 0) {
        $ui.PrepBar.IsIndeterminate = $false
        $pct = [math]::Min(100, 100.0 * $pr[0] / $pr[1])
        $ui.PrepBar.Value = $pct
        $ui.PrepText.Text = ('{0:N0} de {1:N0} shaders ({2:N0}%)' -f $pr[0], $pr[1], [math]::Floor($pct))
    } elseif ($pr) { $ui.PrepText.Text = 'Procurando os shaders do jogo...' }
    if ($script:prep -and $script:prep.HasExited) {
        if ($script:prepOnly) {
            $code = $script:prep.ExitCode
            $t = $ui.PrepTime.Text
            if ($code -eq 0) { Close-Prep "Shaders prontos ($t). Pode jogar." }
            else { Close-Prep "O preparo parou com erro $code ($t). Veja logs\shaders.log.err; o jogo compila o que faltar." }
            return
        }
        $ui.PrepBar.IsIndeterminate = $false; $ui.PrepBar.Value = 100; $ui.PrepText.Text = 'Pronto. Abrindo o jogo...'
        Start-GameNow
    }
})
$ui.BtnPrepSkip.Add_Click({ Start-GameNow })
$ui.BtnPrepCancel.Add_Click({ Close-Prep 'Preparo dos shaders parado. O que já foi feito fica no cache.' })
$win.Add_Closing({ if (-not $script:launching) { Stop-PrepProcess } })

function Test-Core {
    $core = if ($gpu.Amd) { 'larp-amd\larp.exe' } else { 'vodka.exe' }   # ETAPA 80
    if (Test-Path (Join-Path $bin $core)) { return $true }
    # ETAPA 26: codigo-fonte do GitHub no lugar do pacote da Release
    $msg = "Falta o bin\$core`: esta pasta é o código-fonte do VICY67, não o pacote para jogar.`n`nBaixe o VICY67-vX.Y.zip em Assets, na página de Releases, e use a pasta dele.`n`nAbrir a página de download agora?"
    if ([Windows.MessageBox]::Show($msg, 'VICY67', 'YesNo', 'Warning') -eq 'Yes') { Start-Process $releasesUrl }
    $false
}
# grava as escolhas da tela (gerador, multiplicador, estilo, console) e monta os argumentos do launch.ps1;
# o JOGAR e o Preparar shaders usam os mesmos, entao o preparo vale para o jogo
function Save-LaunchChoices {
    $mode = Get-Mode; $mult = Get-Mult; $fgOn = -not $ui.FgOff.IsChecked
    $preset = if ($ui.PresetA.IsChecked) { 'A' } else { 'C' }
    $console = if ($ui.ConX.IsChecked) { 'X' } else { 'S' }
    $generator = if ($mode -eq 'native') { 'dlss' } else { $mode }
    Set-IniValue $settingsIni 'frame_generator' $generator ' = '
    Set-IniValue $settingsIni 'frame_generation' $(if ($fgOn) { $mult } else { 'off' }) ' = '
    if ($mode -eq 'dlss') { Set-IniValue $sm86Ini 'Preset' $preset '=' }
    $state.console = $console; $state.mode = $mode; $state.mult = $mult; $state.preset = $preset; $state.fg = $(if ($fgOn) { 'on' } else { 'off' })   # ETAPA 66: guarda junto o guide_seen
    $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8
    $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$(Join-Path $bin 'launch.ps1')`"")
    if ($console -eq 'S') { $a += '-SeriesS' }
    $a += switch ($mode) { 'dlss' { '-Sm86' } 'native' { '-NativeFg' } default { '-Mvfg' } }
    if ($gpu.Amd) { $a += '-Larp' }
    , $a
}
$ui.BtnPrepare.Add_Click({
    try {
        if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de preparar os shaders.'; return }
        if (-not (Test-Core)) { return }
        if (-not (Get-GameDir)) { Show-GameDir; return }
        Start-Prep (Save-LaunchChoices) -Only
    } catch { $ui.Status.Text = "Erro: $($_.Exception.Message)" }
})

$ui.BtnPlay.Add_Click({
    try {
        if (Test-GameOpen) { $ui.Status.Text = 'O jogo já está aberto.'; return }
        if (-not (Test-Core)) { return }
        if (-not (Get-GameDir)) { Show-GameDir; return }
        if ($gpuUnsupported) {
            $msg = "Sua placa ($($gpu.Name)) não é suportada: o VICY67 é para NVIDIA RTX e, em teste, AMD, e o jogo deve fechar sozinho.`n`nTentar abrir assim mesmo?"
            if ([Windows.MessageBox]::Show($msg, 'VICY67', 'YesNo', 'Warning', 'No') -ne 'Yes') { return }
        }
        $mode = Get-Mode; $mult = Get-Mult; $fgOn = -not $ui.FgOff.IsChecked
        # ETAPA 27: o DLSS Frame Generation (MFG Super Motion e o nativo) exige o Agendamento de GPU do Windows
        if ($fgOn -and $mode -in 'dlss', 'native') {
            # ETAPA 32: estado real pelo driver; o registro sozinho dava falso "desligado"
            $hags = Get-HagsState
            if ($hags -eq 'off') {
                $msg = "O ""Agendamento de GPU acelerado por hardware"" está desligado no Windows.`n`nSem ele a NVIDIA não liga o DLSS Frame Generation, e o MFG Super Motion não carrega.`n`nPara ligar: Configurações > Sistema > Vídeo > Gráficos, ative a opção e reinicie o PC.`n`nSim: abrir essas configurações agora.`nNão: jogar assim mesmo."
                if ([Windows.MessageBox]::Show($msg, 'VICY67', 'YesNo', 'Warning') -eq 'Yes') {
                    Start-Process 'ms-settings:display-advancedgraphics'
                    return
                }
            } elseif ($hags -eq 'reboot') {
                $msg = "O ""Agendamento de GPU acelerado por hardware"" está ligado nas configurações, mas o Windows só aplica depois de reiniciar o PC.`n`nAté reiniciar, a NVIDIA não liga o DLSS Frame Generation, e o MFG Super Motion não carrega.`n`nSim: jogar assim mesmo.`nNão: voltar (reinicie o PC e abra de novo)."
                if ([Windows.MessageBox]::Show($msg, 'VICY67', 'YesNo', 'Warning') -ne 'Yes') { return }
            }
        }
        Start-Prep (Save-LaunchChoices)
    } catch { $ui.Status.Text = "Erro: $($_.Exception.Message)" }
})

$ui.BtnRestore.Add_Click({
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de restaurar.'; return }
    $p = Join-Path $here 'padrao-vicy67'
    try {
        Copy-Item (Join-Path $p 'settings.ini') $settingsIni -Force
        Copy-Item (Join-Path $p 'launch.ps1') (Join-Path $bin 'launch.ps1') -Force
        Copy-Item (Join-Path $p 'vodka.exe') (Join-Path $bin 'vodka.exe') -Force
        Copy-Item (Join-Path $p 'options.ini') (Join-Path $here 'options.ini') -Force
        Copy-Item (Join-Path $p 'menu_style.ini') (Join-Path (Split-Path $settingsIni) 'menu_style.ini') -Force   # F10 com o menu novo (ETAPA 51)
        $ui.Status.Text = 'Padrão do VICY67 restaurado.'
    } catch { $ui.Status.Text = "Erro ao restaurar: $($_.Exception.Message)" }
})

$ui.BtnFolder.Add_Click({ Start-Process explorer.exe $here })

# --- ETAPA 70: saves. O jogo guarda em data\7952987A\saves\<usuario>\<perfil>\ (SARCnnnn = jogos salvos).
$saveRoot = Join-Path $here 'data\7952987A\saves'
function Get-SaveProfiles([string]$root) {
    # perfis = pastas que tem SARC* ou Player* dentro (o perfil do jogo, ex.: 00000000-...-00007952987a)
    if (-not (Test-Path $root)) { return @() }
    # a propria pasta conta: a confirmacao da importacao recebe o perfil direto (antes dizia "0 jogos salvos")
    @(@(Get-Item -LiteralPath $root -Force) + @(Get-ChildItem $root -Directory -Recurse -Depth 6 -ErrorAction SilentlyContinue) | Where-Object {
        @(Get-ChildItem $_.FullName -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'SARC*' -or $_.Name -like 'Player~*' }).Count -gt 0 })
}
function Get-SaveSummary([string]$root) {
    $p = @(Get-SaveProfiles $root)
    if ($p.Count -eq 0) { return @{ Count = 0; Last = $null } }
    $slots = @($p | ForEach-Object { Get-ChildItem $_.FullName -Directory -Filter 'SARC*' -ErrorAction SilentlyContinue })
    $last = $slots | ForEach-Object { Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    @{ Count = $slots.Count; Last = $(if ($last) { $last.LastWriteTime } else { $null }) }
}
function Show-Saves {
    $s = Get-SaveSummary $saveRoot
    $win.FindName('SaveText').Text = $(if ($s.Count -eq 0) { 'Nenhum jogo salvo ainda.' }
        else { '{0} jogo(s) salvo(s), o último em {1:dd/MM/yyyy HH:mm}.' -f $s.Count, $s.Last })
}
function Find-SaveSource([string]$pick) {
    # aceita a pasta da outra instalacao, a data, a 7952987A, a saves ou o proprio perfil
    $cand = @(Get-SaveProfiles $pick)
    $mine = (Resolve-Path $saveRoot -ErrorAction SilentlyContinue).Path
    $cand = @($cand | Where-Object { -not ($mine -and $_.FullName.StartsWith($mine, [StringComparison]::OrdinalIgnoreCase)) } | Where-Object { $_.FullName -notmatch '\\saves-backup' })
    $cand | Sort-Object { (Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1).LastWriteTime } -Descending | Select-Object -First 1
}
function Find-KnownSaves {
    # ETAPA 76: onde o Larp, o LarpCity e o VODKA guardam o save em %LOCALAPPDATA% (os mesmos lugares que o VODKA
    # procura): larp\data e as pastas dos launchers, ate dois niveis abaixo. Do mais novo para o mais antigo.
    $dirs = @(Join-Path $env:LOCALAPPDATA 'larp\data')
    foreach ($d in @(Get-ChildItem $env:LOCALAPPDATA -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -match 'larp|americas|gta|vodka' })) {
        $dirs += Join-Path $d.FullName 'data'
        foreach ($s in @(Get-ChildItem $d.FullName -Directory -Force -ErrorAction SilentlyContinue)) {
            $dirs += Join-Path $s.FullName 'data'
            foreach ($q in @(Get-ChildItem $s.FullName -Directory -Force -ErrorAction SilentlyContinue)) { $dirs += Join-Path $q.FullName 'data' }
        }
    }
    $found = @()
    foreach ($d in @($dirs | Sort-Object -Unique)) {
        $saves = Join-Path $d '7952987A\saves'
        if (-not (Test-Path -LiteralPath $saves)) { continue }
        $p = Find-SaveSource $saves
        if (-not $p) { continue }
        $s = Get-SaveSummary $p.Parent.FullName
        if ($s.Count -gt 0) { $found += [pscustomobject]@{ Dir = $p; Count = $s.Count; Last = $s.Last } }
    }
    @($found | Sort-Object Last -Descending)
}
function Import-Save {
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de importar o save.'; return }
    $src = $null
    $known = @(Find-KnownSaves)
    for ($i = 0; $i -lt $known.Count; $i++) {
        $k = $known[$i]
        $no = if ($i + 1 -lt $known.Count) { 'ver o próximo que achei' } else { 'escolher outra pasta' }
        $msg = "Achei um save do Larp/VODKA ({0} de {1}) em:`n{2}`n`n{3} jogo(s) salvo(s), o último em {4:dd/MM/yyyy HH:mm}.`n`nImportar este? (Não = {5})" -f ($i + 1), $known.Count, $k.Dir.FullName, $k.Count, $k.Last, $no
        $a = [Windows.MessageBox]::Show($msg, 'VICY67', 'YesNoCancel', 'Question')
        if ($a -eq 'Cancel') { return }
        if ($a -eq 'Yes') { $src = $k.Dir; break }
    }
    if (-not $src) {
        Add-Type -AssemblyName System.Windows.Forms
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = 'Escolha a pasta da outra instalação (VICY67, VICY67, Larp ou VODKA) ou a pasta saves dela'
        $dlg.ShowNewFolderButton = $false
        if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
        $src = Find-SaveSource $dlg.SelectedPath
        if (-not $src) { [void][Windows.MessageBox]::Show("Não achei nenhum save em:`n$($dlg.SelectedPath)`n`nEscolha a pasta da outra instalação: a que tem data\7952987A\saves.", 'VICY67', 'OK', 'Warning'); return }
    }
    $s = Get-SaveSummary $src.FullName
    $msg = "Importar o save de:`n$($src.FullName)`n`n{0} jogo(s) salvo(s), o último em {1:dd/MM/yyyy HH:mm}.`n`nO save atual será guardado em data\7952987A\saves-backup antes, e o importado entra no lugar dele." -f $s.Count, $s.Last
    if ([Windows.MessageBox]::Show($msg, 'VICY67', 'YesNo', 'Question') -ne 'Yes') { return }
    try {
        $dest = @(Get-SaveProfiles $saveRoot) | Select-Object -First 1
        if ($dest) {
            $bk = Join-Path $here ('data\7952987A\saves-backup\' + (Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'))
            New-Item -ItemType Directory -Force $bk | Out-Null
            Copy-Item $saveRoot $bk -Recurse -Force -ErrorAction Stop
            $destPath = $dest.FullName
            Remove-Item $destPath -Recurse -Force -ErrorAction Stop
        } else {
            # sem save ainda: usa o mesmo caminho relativo da origem (usuario\perfil)
            $destPath = Join-Path $saveRoot ((Split-Path (Split-Path $src.FullName -Parent) -Leaf) + '\' + $src.Name)
        }
        New-Item -ItemType Directory -Force $destPath | Out-Null
        Copy-Item (Join-Path $src.FullName '*') $destPath -Recurse -Force -ErrorAction Stop
        Show-Saves; $ui.Status.Text = 'Save importado. O anterior ficou em saves-backup.'
    } catch { [void][Windows.MessageBox]::Show("Não deu para importar: $($_.Exception.Message)`nO backup do save atual está em data\7952987A\saves-backup.", 'VICY67', 'OK', 'Error') }
}
$win.FindName('BtnSaveOpen').Add_Click({
    New-Item -ItemType Directory -Force $saveRoot | Out-Null
    $p = @(Get-SaveProfiles $saveRoot) | Select-Object -First 1
    Start-Process explorer.exe $(if ($p) { $p.FullName } else { $saveRoot })
})
$win.FindName('BtnSaveImport').Add_Click({ Import-Save })
Show-Saves

# --- versao, aviso de versao nova (ETAPA 28) e atualizacao automatica ---
# VICY67: quando sai uma Release nova no GitHub, o launcher baixa o VICY67-vX.Y.zip dela, extrai em cache\update
# e, depois de fechar, um script copia os arquivos novos por cima e reabre o launcher. Ficam os arquivos de cada PC:
# options.ini, bindings.ini, controls.ini, configuracoes do jogo (data\*\settings.ini e menu_style.ini), saves,
# cache de shaders, logs, pasta do jogo e as escolhas do launcher.
$win.FindName('VerRun').Text = " v$appVersion"
$curVersion = if ($env:VICY67_TEST_VERSION) { $env:VICY67_TEST_VERSION } else { $appVersion }   # so para teste
$updApi = if ($env:VICY67_UPDATE_API) { $env:VICY67_UPDATE_API } else { 'https://api.github.com/repos/GelattoGames/VICY67/releases/latest' }
function Test-Newer([string]$tag) { try { [version]($tag.Trim().TrimStart('v', 'V')) -gt [version]$curVersion } catch { $false } }
$updDir = Join-Path $here 'cache\update'
$updState = [hashtable]::Synchronized(@{})
$script:updInfo = $null
function Show-Update([string]$tag) {
    $ui.UpdateBox.Tag = "Nova versão $tag disponível!"

    $ui.UpdateBox.Visibility = 'Visible'
}
$applyScript = @'
# VICY67: aplica a atualizacao baixada pelo launcher. Espera o launcher fechar, copia os arquivos novos
# por cima (sem tocar nos arquivos de cada PC) e abre o launcher de novo.
param([string]$Src, [string]$Dest, [int]$WaitPid, [string]$Log)
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force (Split-Path $Log) | Out-Null
function Write-Log([string]$t) { Add-Content -LiteralPath $Log "$(Get-Date -Format s) $t" }
try { Wait-Process -Id $WaitPid -Timeout 60 -ErrorAction SilentlyContinue } catch {}
Start-Sleep -Milliseconds 800
$keep = 'options.ini', 'bindings.ini', 'controls.ini', 'game-dir.txt', 'bin\launcher.json', 'bin\sm86\dlssg_sm86.ini'
$fail = @(); $n = 0
foreach ($f in Get-ChildItem -LiteralPath $Src -Recurse -File) {
    $rel = $f.FullName.Substring($Src.TrimEnd('\').Length + 1)
    $dst = Join-Path $Dest $rel
    if ((Test-Path -LiteralPath $dst) -and ($keep -contains $rel -or $rel -match '^data\\[^\\]+\\(settings|menu_style)\.ini$')) { continue }
    $ok = $false
    for ($t = 0; $t -lt 15 -and -not $ok; $t++) {
        try {
            New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
            Copy-Item -LiteralPath $f.FullName -Destination $dst -Force; $ok = $true; $n++
        } catch { Start-Sleep -Seconds 1 }
    }
    if (-not $ok) { $fail += $rel }
}
Write-Log "atualizacao aplicada: $n arquivos copiados de $Src; falharam: $($fail -join ', ')"
if ($fail) {
    Add-Type -AssemblyName PresentationFramework
    [Windows.MessageBox]::Show("Alguns arquivos não foram atualizados (estavam em uso):`n`n$($fail -join "`n")`n`nFeche o jogo e abra o VICY67 de novo para tentar outra vez.", 'VICY67') | Out-Null
} else {
    Remove-Item -LiteralPath (Split-Path $Src -Parent) -Recurse -Force -ErrorAction SilentlyContinue
}
$exe = Join-Path $Dest 'VICY67 Launcher.exe'
if (Test-Path -LiteralPath $exe) { Start-Process -FilePath $exe -WorkingDirectory $Dest }
else { Start-Process powershell -ArgumentList '-NoProfile', '-STA', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-File', "`"$(Join-Path $Dest 'bin\launcher.ps1')`"" -WorkingDirectory $Dest -WindowStyle Hidden }
'@
function Start-SelfUpdate {
    $i = $script:updInfo
    if (-not $i -or -not $i.url) { Start-Process $releasesUrl; return }   # Release sem o zip: abre a pagina
    if (Test-GameOpen) { $ui.Status.Text = "Feche o jogo para atualizar o VICY67 para a $($i.tag)."; return }
    if ($script:prep) { return }
    $ui.UpdDesc.Text = "Baixando a versão $($i.tag) do GitHub ($([math]::Round($i.size / 1MB)) MB). Suas configurações, saves e o cache de shaders ficam como estão. O launcher abre de novo sozinho."
    $ui.UpdBar.IsIndeterminate = $true; $ui.UpdText.Text = 'Conectando ao GitHub...'; $ui.BtnUpdLater.IsEnabled = $true
    $ui.Upd.Visibility = 'Visible'
    $updState.Clear(); $updState.done = 0L; $updState.total = [long]$i.size; $updState.phase = 'download'; $updState.cancel = $false
    $script:updWorker = [powershell]::Create().AddScript({
        param($url, $dir, $st)
        try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            if (Test-Path -LiteralPath $dir) { Remove-Item -LiteralPath $dir -Recurse -Force }
            New-Item -ItemType Directory -Force $dir | Out-Null
            $zip = Join-Path $dir 'update.zip'
            $req = [Net.HttpWebRequest]::Create($url); $req.UserAgent = 'VICY67-Launcher'; $req.Timeout = 30000; $req.ReadWriteTimeout = 60000
            $resp = $req.GetResponse(); $in = $resp.GetResponseStream(); $out = [IO.File]::Create($zip)
            try {
                $buf = New-Object byte[] 1048576
                while (($n = $in.Read($buf, 0, $buf.Length)) -gt 0) {
                    if ($st.cancel) { throw 'cancelado' }
                    $out.Write($buf, 0, $n); $st.done += $n
                }
            } finally { $out.Close(); $in.Close(); $resp.Close() }
            if ($st.total -gt 0 -and (Get-Item -LiteralPath $zip).Length -ne $st.total) { throw 'o download veio incompleto' }
            if ($st.cancel) { throw 'cancelado' }
            $st.phase = 'extract'
            $x = Join-Path $dir 'novo'
            Add-Type -AssemblyName System.IO.Compression.FileSystem
            [IO.Compression.ZipFile]::ExtractToDirectory($zip, $x)
            Remove-Item -LiteralPath $zip -Force
            if (-not (Test-Path (Join-Path $x 'bin\launcher.ps1'))) {
                $sub = Get-ChildItem -LiteralPath $x -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'bin\launcher.ps1') } | Select-Object -First 1
                if (-not $sub) { throw 'o zip da Release não tem o bin\launcher.ps1' }
                $x = $sub.FullName
            }
            $st.src = $x; $st.phase = 'ready'
        } catch { $st.error = "$($_.Exception.Message)"; $st.phase = 'error' }
    }).AddArgument($i.url).AddArgument($updDir).AddArgument($updState)
    $null = $script:updWorker.BeginInvoke()
    $updTick.Start()
}
$updTick = New-Object Windows.Threading.DispatcherTimer
$updTick.Interval = [TimeSpan]::FromMilliseconds(400)
$updTick.Add_Tick({
    switch ($updState.phase) {
        'download' {
            if ($updState.total -gt 0 -and $updState.done -gt 0) {
                $ui.UpdBar.IsIndeterminate = $false
                $pct = [math]::Min(100, 100.0 * $updState.done / $updState.total)
                $ui.UpdBar.Value = $pct
                $ui.UpdText.Text = ('{0:N0} de {1:N0} MB ({2:N0}%)' -f ($updState.done / 1MB), ($updState.total / 1MB), [math]::Floor($pct))
            }
        }
        'extract' { $ui.UpdBar.IsIndeterminate = $true; $ui.UpdText.Text = 'Extraindo os arquivos...'; $ui.BtnUpdLater.IsEnabled = $false }
        'ready' {
            $updTick.Stop()
            if ($updState.cancel) { return }
            $ui.UpdText.Text = 'Instalando e reabrindo o launcher...'
            $ap = Join-Path $updDir 'aplicar.ps1'
            Set-Content -LiteralPath $ap $applyScript -Encoding UTF8
            $script:launching = $true
            Start-Process powershell -WindowStyle Hidden -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-File', "`"$ap`"",
                '-Src', "`"$($updState.src)`"", '-Dest', "`"$here`"", '-WaitPid', $PID, '-Log', "`"$(Join-Path $here 'logs\update.log')`""
            $win.Close()
        }
        'error' {
            $updTick.Stop()
            $ui.Upd.Visibility = 'Collapsed'
            if (-not $updState.cancel) { $ui.Status.Text = "Não deu para atualizar: $($updState.error). Clique no aviso para tentar de novo." }
        }
    }
})
$ui.BtnUpdLater.Add_Click({
    $updState.cancel = $true
    $ui.Upd.Visibility = 'Collapsed'
    $ui.Status.Text = 'Atualização adiada. Clique no aviso de versão nova para atualizar.'
})
$ui.UpdateBox.Add_Click({ Start-SelfUpdate })
if ($env:VICY67_LAUNCHER_FAKE_LATEST) {
    # so para teste: finge que esta e a ultima versao no GitHub
    if (Test-Newer $env:VICY67_LAUNCHER_FAKE_LATEST) { Show-Update $env:VICY67_LAUNCHER_FAKE_LATEST }
} elseif (-not $env:VICY67_LAUNCHER_SNAPSHOT) {
    # pergunta ao GitHub a ultima Release sem travar a janela; sem internet, nao mostra nada
    $updPs = [powershell]::Create().AddScript({
        param($api)
        try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            $r = Invoke-RestMethod $api -Headers @{ 'User-Agent' = 'VICY67-Launcher' } -TimeoutSec 8
            $a = @($r.assets | Where-Object { $_.name -match '^VICY67-.*\.zip$' }) | Select-Object -First 1
            @{ tag = "$($r.tag_name)"; url = $(if ($a) { "$($a.browser_download_url)" }); size = $(if ($a) { [long]$a.size } else { 0L }) }
        } catch { $null }
    }).AddArgument($updApi)
    $updAsync = $updPs.BeginInvoke()
    $updTimer = New-Object Windows.Threading.DispatcherTimer
    $updTimer.Interval = [TimeSpan]::FromMilliseconds(400)
    $updTimer.Add_Tick({
        if (-not $updAsync.IsCompleted) { return }
        $updTimer.Stop()
        try {
            $info = @($updPs.EndInvoke($updAsync))[0]
            if ($info -and $info.tag -and (Test-Newer $info.tag)) {
                $script:updInfo = $info
                Show-Update $info.tag
                # atualiza sozinho ao abrir, se o jogo e o preparo dos shaders nao estiverem rodando
                if ($info.url -and -not (Test-GameOpen) -and -not $script:prep -and $env:VICY67_NO_AUTOUPDATE -ne '1') { Start-SelfUpdate }
            }
        } catch {}
        $updPs.Dispose()
    })
    $updTimer.Start()
}


if ($env:VICY67_LAUNCHER_PAGE -eq 'graphics') { $win.FindName('NavGraphics').IsChecked = $true }   # so para conferir o visual
if ($env:VICY67_LAUNCHER_PAGE -eq 'prep') { $ui.Prep.Visibility = 'Visible'; $ui.PrepBar.IsIndeterminate = $false; $ui.PrepBar.Value = 38; $ui.PrepText.Text = '9.920 de 25.985 shaders (38%)'; $ui.PrepTime.Text = '13:30' }   # so para conferir o visual
if ($env:VICY67_LAUNCHER_PAGE -eq 'update') { Show-Update 'v1.2'; $ui.Upd.Visibility = 'Visible'; $ui.UpdDesc.Text = 'Baixando a versão v1.2 do GitHub (171 MB). Suas configurações, saves e o cache de shaders ficam como estão. O launcher abre de novo sozinho.'; $ui.UpdBar.IsIndeterminate = $false; $ui.UpdBar.Value = 46; $ui.UpdText.Text = '79 de 171 MB (46%)' }   # so para conferir o visual
if ($env:VICY67_LAUNCHER_PAGE -eq 'scroll') { $win.FindName('PagePlay').ScrollToEnd() }   # so para conferir o visual
if ($env:VICY67_LAUNCHER_SNAPSHOT) {
    # so para conferir o visual: desenha a janela num PNG e sai, sem abrir nada
    $win.Show(); $win.UpdateLayout()
    $rtb = New-Object Windows.Media.Imaging.RenderTargetBitmap ([int]$win.ActualWidth), ([int]$win.ActualHeight), 96, 96, ([Windows.Media.PixelFormats]::Pbgra32)
    $rtb.Render($win)
    $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder
    $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($rtb))
    $fs = [IO.File]::Create($env:VICY67_LAUNCHER_SNAPSHOT); $enc.Save($fs); $fs.Close()
    $win.Close(); return
}
$null = $win.ShowDialog()
