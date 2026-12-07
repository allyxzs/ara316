with Ada.Command_Line;
with Ada.Exceptions;
with Ada.Strings;
with Ada.Strings.Fixed;
with Ada.Text_IO;

procedure Ara316 is
   package CLI renames Ada.Command_Line;
   package IO renames Ada.Text_IO;
   subtype Real is Long_Float;
   type Matrix is array (Positive range <>, Positive range <>) of Real;
   type Vector is array (Positive range <>) of Real;
   Epsilon : constant Real := 1.0E-12;

   function Count_Items (Source : String; Delimiter : Character) return Natural is
      Count : Natural := 1;
   begin
      for C of Source loop
         if C = Delimiter then Count := Count + 1; end if;
      end loop;
      return Count;
   end Count_Items;

   function Next_Token
     (Source : String; Delimiter : Character; Start : in out Positive)
      return String
   is
   begin
      if Start > Source'Last then return ""; end if;
      for I in Start .. Source'Last loop
         if Source (I) = Delimiter then
            declare
               Part : constant String := Source (Start .. I - 1);
            begin
               Start := I + 1;
               return Part;
            end;
         end if;
      end loop;
      declare
         Part : constant String := Source (Start .. Source'Last);
      begin
         Start := Source'Last + 1;
         return Part;
      end;
   end Next_Token;

   function Clean (Source : String) return String is
     (Ada.Strings.Fixed.Trim (Source, Ada.Strings.Both));

   function Parse_Matrix (Source : String) return Matrix is
      Rows : constant Natural := Count_Items (Source, ';');
      First_Row_Start : Positive := Source'First;
      First_Row : constant String := Next_Token (Source, ';', First_Row_Start);
      N : constant Natural := Count_Items (First_Row, ',');
   begin
      if Rows = 0 or else Rows > 20 or else N /= Rows then
         raise Constraint_Error with "informe uma matriz quadrada com até 20 linhas";
      end if;
      declare
         Result : Matrix (1 .. N, 1 .. N);
         Row_Start : Positive := Source'First;
      begin
         for I in 1 .. N loop
            declare
               Row : constant String := Next_Token (Source, ';', Row_Start);
               Col_Start : Positive := Row'First;
            begin
               if Count_Items (Row, ',') /= N then
                  raise Constraint_Error with "todas as linhas precisam ter a mesma quantidade de valores";
               end if;
               for J in 1 .. N loop
                  declare
                     Token : constant String := Clean (Next_Token (Row, ',', Col_Start));
                  begin
                     if Token'Length = 0 then
                        raise Constraint_Error with "valor vazio na matriz";
                     end if;
                     Result (I, J) := Real'Value (Token);
                  end;
               end loop;
            end;
         end loop;
         return Result;
      end;
   end Parse_Matrix;

   function Parse_Vector (Source : String; N : Positive) return Vector is
      Result : Vector (1 .. N);
      Start : Positive := Source'First;
   begin
      if Count_Items (Source, ',') /= N then
         raise Constraint_Error with "o vetor precisa ter a mesma dimensão da matriz";
      end if;
      for I in 1 .. N loop
         declare
            Token : constant String := Clean (Next_Token (Source, ',', Start));
         begin
            if Token'Length = 0 then raise Constraint_Error with "valor vazio no vetor"; end if;
            Result (I) := Real'Value (Token);
         end;
      end loop;
      return Result;
   end Parse_Vector;

   function Determinant (A : Matrix) return Real is
      N : constant Positive := A'Length (1);
      Work : Matrix (1 .. N, 1 .. N) := A;
      Sign : Real := 1.0;
      Answer : Real := 1.0;
      Scale : Real := 0.0;
   begin
      for I in 1 .. N loop
         for J in 1 .. N loop
            if abs Work (I, J) > Scale then Scale := abs Work (I, J); end if;
         end loop;
      end loop;
      for K in 1 .. N loop
         declare
            Pivot_Row : Positive := K;
            Best : Real := abs Work (K, K);
         begin
            if K < N then
               for I in K + 1 .. N loop
                  if abs Work (I, K) > Best then
                     Pivot_Row := I;
                     Best := abs Work (I, K);
                  end if;
               end loop;
            end if;
            if Best <= Epsilon * Scale then return 0.0; end if;
            if Pivot_Row /= K then
               for J in 1 .. N loop
                  declare Temp : constant Real := Work (K, J); begin
                     Work (K, J) := Work (Pivot_Row, J);
                     Work (Pivot_Row, J) := Temp;
                  end;
               end loop;
               Sign := -Sign;
            end if;
            declare Pivot : constant Real := Work (K, K); begin
               Answer := Answer * Pivot;
               if K < N then
                  for I in K + 1 .. N loop
                     declare Factor : constant Real := Work (I, K) / Pivot; begin
                        for J in K + 1 .. N loop
                           Work (I, J) := Work (I, J) - Factor * Work (K, J);
                        end loop;
                     end;
                  end loop;
               end if;
            end;
         end;
      end loop;
      return Sign * Answer;
   end Determinant;

   procedure Reduce (Work : in out Matrix; N : Positive; Singular : out Boolean) is
      Scale : Real := 0.0;
   begin
      for I in 1 .. N loop
         for J in 1 .. N loop
            if abs Work (I, J) > Scale then Scale := abs Work (I, J); end if;
         end loop;
      end loop;
      Singular := False;
      for K in 1 .. N loop
         declare
            Pivot_Row : Positive := K;
            Best : Real := abs Work (K, K);
         begin
            if K < N then
               for I in K + 1 .. N loop
                  if abs Work (I, K) > Best then
                     Pivot_Row := I;
                     Best := abs Work (I, K);
                  end if;
               end loop;
            end if;
            if Best <= Epsilon * Scale then
               Singular := True;
               return;
            end if;
            if Pivot_Row /= K then
               for J in Work'Range (2) loop
                  declare Temp : constant Real := Work (K, J); begin
                     Work (K, J) := Work (Pivot_Row, J);
                     Work (Pivot_Row, J) := Temp;
                  end;
               end loop;
            end if;
            declare Pivot : constant Real := Work (K, K); begin
               for J in Work'Range (2) loop Work (K, J) := Work (K, J) / Pivot; end loop;
            end;
            for I in 1 .. N loop
               if I /= K then
                  declare Factor : constant Real := Work (I, K); begin
                     for J in Work'Range (2) loop
                        Work (I, J) := Work (I, J) - Factor * Work (K, J);
                     end loop;
                     Work (I, K) := 0.0;
                  end;
               end if;
            end loop;
         end;
      end loop;
   end Reduce;

   function Solve (A : Matrix; B : Vector) return Vector is
      N : constant Positive := A'Length (1);
      Work : Matrix (1 .. N, 1 .. N + 1);
      Singular : Boolean;
      Answer : Vector (1 .. N);
   begin
      for I in 1 .. N loop
         for J in 1 .. N loop Work (I, J) := A (I, J); end loop;
         Work (I, N + 1) := B (I);
      end loop;
      Reduce (Work, N, Singular);
      if Singular then raise Constraint_Error with "a matriz é singular; o sistema não tem solução única"; end if;
      for I in 1 .. N loop Answer (I) := Work (I, N + 1); end loop;
      return Answer;
   end Solve;

   function Inverse (A : Matrix) return Matrix is
      N : constant Positive := A'Length (1);
      Work : Matrix (1 .. N, 1 .. 2 * N);
      Singular : Boolean;
      Answer : Matrix (1 .. N, 1 .. N);
   begin
      for I in 1 .. N loop
         for J in 1 .. N loop
            Work (I, J) := A (I, J);
            Work (I, N + J) := (if I = J then 1.0 else 0.0);
         end loop;
      end loop;
      Reduce (Work, N, Singular);
      if Singular then raise Constraint_Error with "a matriz singular não possui inversa"; end if;
      for I in 1 .. N loop
         for J in 1 .. N loop Answer (I, J) := Work (I, N + J); end loop;
      end loop;
      return Answer;
   end Inverse;

   procedure Show_Vector (V : Vector) is
   begin
      for I in V'Range loop
         IO.Put_Line ("  x" & Positive'Image (I) & " = " & Real'Image (V (I)));
      end loop;
   end Show_Vector;

   procedure Show_Matrix (M : Matrix) is
   begin
      for I in M'Range (1) loop
         IO.Put ("  [");
         for J in M'Range (2) loop
            if J > M'First (2) then IO.Put (", "); end if;
            IO.Put (Real'Image (M (I, J)));
         end loop;
         IO.Put_Line ("]");
      end loop;
   end Show_Matrix;

   procedure Banner (Title : String) is
   begin
      IO.Put_Line ("╭────────────────────────────────────────────────╮");
      IO.Put_Line ("│  " & Title & "  │");
      IO.Put_Line ("╰────────────────────────────────────────────────╯");
   end Banner;

   procedure Usage is
   begin
      IO.Put_Line ("ARA 316 · MatriX Ada");
      IO.Put_Line ("Uso:");
      IO.Put_Line ("  ara316 solve <matriz> <vetor>       resolve Ax = b");
      IO.Put_Line ("  ara316 determinant <matriz>         calcula o determinante");
      IO.Put_Line ("  ara316 inverse <matriz>             calcula a inversa");
      IO.Put_Line ("Formato: matriz 'a,b;c,d' e vetor 'x,y'");
   end Usage;

begin
   if CLI.Argument_Count < 2 then Usage; return; end if;
   declare
      Mode : constant String := CLI.Argument (1);
      A : constant Matrix := Parse_Matrix (CLI.Argument (2));
      N : constant Positive := A'Length (1);
   begin
      if Mode = "solve" then
         if CLI.Argument_Count < 3 then raise Constraint_Error with "informe o vetor independente"; end if;
         declare
            B : constant Vector := Parse_Vector (CLI.Argument (3), N);
            X : constant Vector := Solve (A, B);
         begin
            Banner ("ARA 316 · Solução do sistema Ax = b");
            IO.Put_Line ("Solução:");
            Show_Vector (X);
            IO.Put_Line ("Determinante = " & Real'Image (Determinant (A)));
            IO.Put_Line ("Pivoteamento parcial · aritmética de ponto flutuante");
         end;
      elsif Mode = "determinant" then
         Banner ("ARA 316 · Determinante");
         IO.Put_Line ("det(A) = " & Real'Image (Determinant (A)));
      elsif Mode = "inverse" then
         Banner ("ARA 316 · Matriz inversa A⁻¹");
         Show_Matrix (Inverse (A));
      else
         Usage;
      end if;
   end;
exception
   when E : Constraint_Error =>
      IO.Put_Line (IO.Standard_Error, "Erro: " & Ada.Exceptions.Exception_Message (E));
      CLI.Set_Exit_Status (CLI.Failure);
   when E : others =>
      IO.Put_Line (IO.Standard_Error, "Erro inesperado: " & Ada.Exceptions.Exception_Message (E));
      CLI.Set_Exit_Status (CLI.Failure);
end Ara316;
