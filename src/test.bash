#!/bin/bash
# test_simple.bash

echo "=== Создаем тестовые файлы ==="
echo "test1" > test1.txt
echo "test2" > test2.txt
echo "test3" > test3.txt

echo "=== Запускаем удаление ==="
./1_rm_trash.bash test1.txt test2.txt test3.txt

echo
echo "=== Проверяем корзину ==="
echo "Файлы в корзине:"
ls -la ~/.trash/

echo
echo "=== Содержимое лога ==="
cat ~/.trash.log

echo
echo "=== Проверяем формат имен ==="
for file in ~/.trash/*; do
    if [ -f "$file" ]; then
        name=$(basename "$file")
        echo "Файл: $name"
        if [[ "$name" =~ ^([^@]+)@([0-9]{4}-[0-9]{2}-[0-9]{2}_[0-9]{2}-[0-9]{2}-[0-9]{2})@([0-9]+)$ ]]; then
            echo "  ✓ Правильный формат"
            echo "  - Имя: ${BASH_REMATCH[1]}"
            echo "  - Время: ${BASH_REMATCH[2]}"
            echo "  - Inode: ${BASH_REMATCH[3]}"
            
            # Проверяем формат времени
            if [[ "${BASH_REMATCH[2]}" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}_[0-9]{2}-[0-9]{2}-[0-9]{2}$ ]]; then
                echo "  ✓ Время в формате YYYY-mm-dd_HH-MM-SS"
            else
                echo "  ✗ Неправильный формат времени"
            fi
        else
            echo "  ✗ Неправильный формат имени"
        fi
        echo
    fi
done

# Очистка
rm -f test1.txt test2.txt test3.txt
rm -rf ~/.trash ~/.trash.log